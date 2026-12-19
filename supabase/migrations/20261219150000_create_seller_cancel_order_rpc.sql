
-- T19: Seller cancels an order and restores stock atomically.

-- 1. Add cancellation reason column.
ALTER TABLE public.orders
ADD COLUMN IF NOT EXISTS cancellation_reason TEXT;


-- 2. Seller cancellation RPC.
CREATE OR REPLACE FUNCTION public.cancel_seller_order(
    p_order_id UUID,
    p_reason TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
    v_store_id UUID;
    v_order_status TEXT;
    v_payment_status TEXT;
    v_stock_deducted BOOLEAN;
    v_item RECORD;
    v_product_store_id UUID;
    v_current_stock INTEGER;
    v_new_stock INTEGER;
BEGIN
    v_user_id := auth.uid();

    -- Require authentication.
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    -- Validate cancellation reason.
    IF p_reason IS NULL OR LENGTH(TRIM(p_reason)) = 0 THEN
        RAISE EXCEPTION 'Cancellation reason is required';
    END IF;

    IF LENGTH(TRIM(p_reason)) > 500 THEN
        RAISE EXCEPTION
            'Cancellation reason must not exceed 500 characters';
    END IF;

    -- Verify seller role.
    IF NOT EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = v_user_id
          AND p.role = 'seller'
    ) THEN
        RAISE EXCEPTION 'Only sellers can cancel orders';
    END IF;

    -- Lock the order.
    SELECT
        o.store_id,
        o.order_status,
        o.stock_deducted,
        o.payment_status
    INTO
        v_store_id,
        v_order_status,
        v_stock_deducted,
        v_payment_status
    FROM public.orders o
    WHERE o.id = p_order_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Order not found';
    END IF;

    -- Verify store ownership.
    IF NOT EXISTS (
        SELECT 1
        FROM public.stores s
        WHERE s.id = v_store_id
          AND s.owner_id = v_user_id
    ) THEN
        RAISE EXCEPTION 'You do not own this order';
    END IF;

    -- Paid orders require a separate refund process.
    IF LOWER(COALESCE(v_payment_status, '')) = 'paid' THEN
        RAISE EXCEPTION
            'Paid orders cannot be cancelled without a refund process';
    END IF;

    -- Idempotent retry: do not restore stock twice.
    IF v_order_status = 'cancelled' THEN
        RETURN jsonb_build_object(
            'success', TRUE,
            'message', 'Order was already cancelled',
            'order_id', p_order_id,
            'already_cancelled', TRUE
        );
    END IF;

    -- Only pending and processing orders can be cancelled.
    IF v_order_status NOT IN ('pending', 'processing') THEN
        RAISE EXCEPTION
            'Order cannot be cancelled in its current state';
    END IF;

    -- If stock was not deducted, there must be no OUT movement.
    IF NOT v_stock_deducted AND EXISTS (
        SELECT 1
        FROM public.stock_movements sm
        WHERE sm.order_id = p_order_id
          AND sm.movement_type = 'OUT'
    ) THEN
        RAISE EXCEPTION
            'Inconsistent order: OUT movement exists but stock_deducted is false';
    END IF;

    IF v_stock_deducted THEN

        -- Reject missing or invalid product references.
        IF NOT EXISTS (
            SELECT 1
            FROM public.order_items oi
            WHERE oi.order_id = p_order_id
        ) THEN
            RAISE EXCEPTION 'Order has no items to restore';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM public.order_items oi
            WHERE oi.order_id = p_order_id
              AND oi.product_id IS NULL
        ) THEN
            RAISE EXCEPTION
                'Cannot restore stock: an order item has no product reference';
        END IF;

        -- Verify that OUT movements match the ordered quantities.
        IF EXISTS (
            SELECT 1
            FROM (
                SELECT
                    oi.product_id,
                    SUM(oi.quantity)::BIGINT AS total_quantity
                FROM public.order_items oi
                WHERE oi.order_id = p_order_id
                GROUP BY oi.product_id
            ) items
            LEFT JOIN (
                SELECT
                    sm.product_id,
                    SUM(sm.quantity_change)::BIGINT AS total_out
                FROM public.stock_movements sm
                WHERE sm.order_id = p_order_id
                  AND sm.movement_type = 'OUT'
                GROUP BY sm.product_id
            ) movements
                ON movements.product_id = items.product_id
            WHERE COALESCE(movements.total_out, 0)
                <> -items.total_quantity
        ) THEN
            RAISE EXCEPTION
                'Inconsistent stock movements: OUT quantities do not match order items';
        END IF;

        -- Reject unexpected OUT movements.
        IF EXISTS (
            SELECT 1
            FROM public.stock_movements sm
            WHERE sm.order_id = p_order_id
              AND sm.movement_type = 'OUT'
              AND NOT EXISTS (
                  SELECT 1
                  FROM public.order_items oi
                  WHERE oi.order_id = p_order_id
                    AND oi.product_id = sm.product_id
              )
        ) THEN
            RAISE EXCEPTION
                'Inconsistent stock movements: unexpected OUT movement exists';
        END IF;

        -- Reject an order that already has a RETURN movement.
        IF EXISTS (
            SELECT 1
            FROM public.stock_movements sm
            WHERE sm.order_id = p_order_id
              AND sm.movement_type = 'RETURN'
        ) THEN
            RAISE EXCEPTION
                'Inconsistent order: RETURN movement already exists';
        END IF;

        -- Lock involved products in a consistent order.
        PERFORM p.id
        FROM public.products p
        JOIN (
            SELECT DISTINCT oi.product_id
            FROM public.order_items oi
            WHERE oi.order_id = p_order_id
        ) item_products
            ON item_products.product_id = p.id
        ORDER BY p.id
        FOR UPDATE OF p;

        -- Restore each product once, including duplicate order items.
        FOR v_item IN
            SELECT
                oi.product_id,
                SUM(oi.quantity)::BIGINT AS total_quantity
            FROM public.order_items oi
            WHERE oi.order_id = p_order_id
            GROUP BY oi.product_id
            ORDER BY oi.product_id
        LOOP
            IF v_item.total_quantity <= 0
               OR v_item.total_quantity > 2147483647 THEN
                RAISE EXCEPTION 'Invalid product quantity';
            END IF;

            SELECT
                p.store_id,
                p.stock
            INTO
                v_product_store_id,
                v_current_stock
            FROM public.products p
            WHERE p.id = v_item.product_id;

            IF NOT FOUND THEN
                RAISE EXCEPTION
                    'Product not found: %',
                    v_item.product_id;
            END IF;

            IF v_product_store_id <> v_store_id THEN
                RAISE EXCEPTION
                    'Order contains a product from another store';
            END IF;

            v_new_stock :=
                v_current_stock + v_item.total_quantity::INTEGER;

            UPDATE public.products
            SET stock = v_new_stock
            WHERE id = v_item.product_id;

            -- Record stock restoration.
            INSERT INTO public.stock_movements (
                product_id,
                order_id,
                actor_id,
                movement_type,
                quantity_change,
                note,
                idempotency_key
            )
            VALUES (
                v_item.product_id,
                p_order_id,
                v_user_id,
                'RETURN',
                v_item.total_quantity::INTEGER,
                'Stock restored because seller cancelled order',
                'order:' || p_order_id::TEXT ||
                    ':product:' || v_item.product_id::TEXT || ':return'
            );
        END LOOP;
    END IF;

    -- Update order after all stock operations succeed.
    UPDATE public.orders
    SET
        order_status = 'cancelled',
        cancellation_reason = TRIM(p_reason),
        updated_at = NOW()
    WHERE id = p_order_id;

    RETURN jsonb_build_object(
        'success', TRUE,
        'message', 'Order cancelled successfully',
        'order_id', p_order_id,
        'stock_restored', v_stock_deducted,
        'already_cancelled', FALSE
    );

END;
$$;


-- 3. Restrict execution permissions.
REVOKE ALL ON FUNCTION public.cancel_seller_order(UUID, TEXT)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.cancel_seller_order(UUID, TEXT)
TO authenticated;

