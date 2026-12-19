
-- T19: Seller accepts an order and deducts stock atomically.

CREATE OR REPLACE FUNCTION public.accept_seller_order(
    p_order_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id uuid;
    v_store_id uuid;
    v_order_status text;
    v_stock_deducted boolean;
    v_item record;
    v_product_store_id uuid;
    v_product_active boolean;
    v_current_stock integer;
    v_new_stock integer;
BEGIN
    v_user_id := auth.uid();

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    -- Verify seller role.
    IF NOT EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = v_user_id
          AND p.role = 'seller'
    ) THEN
        RAISE EXCEPTION 'Only sellers can accept orders';
    END IF;

    -- Lock the order to prevent concurrent processing.
    SELECT o.store_id, o.order_status, o.stock_deducted
    INTO v_store_id, v_order_status, v_stock_deducted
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

    -- Idempotent retry: do not deduct stock twice.
    IF v_order_status = 'processing'
       AND v_stock_deducted = true THEN
        RETURN jsonb_build_object(
            'success', true,
            'message', 'Order was already accepted',
            'order_id', p_order_id,
            'already_processed', true
        );
    END IF;

    IF v_order_status <> 'pending' OR v_stock_deducted THEN
        RAISE EXCEPTION 'Order cannot be accepted in its current state';
    END IF;

    -- Prevent accepting an order that already has an OUT movement.
    IF EXISTS (
        SELECT 1
        FROM public.stock_movements sm
        WHERE sm.order_id = p_order_id
          AND sm.movement_type = 'OUT'
    ) THEN
        RAISE EXCEPTION
            'Inconsistent order: stock movement already exists';
    END IF;

    -- Reject empty orders or items without a product reference.
    IF NOT EXISTS (
        SELECT 1
        FROM public.order_items oi
        WHERE oi.order_id = p_order_id
    ) THEN
        RAISE EXCEPTION 'Order has no items';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.order_items oi
        WHERE oi.order_id = p_order_id
          AND oi.product_id IS NULL
    ) THEN
        RAISE EXCEPTION 'Order contains an invalid product reference';
    END IF;

    -- Lock all involved products in a consistent order.
    PERFORM p.id
    FROM public.products p
    JOIN (
        SELECT DISTINCT oi.product_id
        FROM public.order_items oi
        WHERE oi.order_id = p_order_id
    ) item_products ON item_products.product_id = p.id
    ORDER BY p.id
    FOR UPDATE OF p;

    -- Aggregate duplicate product items and process each product once.
    FOR v_item IN
        SELECT
            oi.product_id,
            SUM(oi.quantity)::bigint AS total_quantity
        FROM public.order_items oi
        WHERE oi.order_id = p_order_id
        GROUP BY oi.product_id
        ORDER BY oi.product_id
    LOOP
        IF v_item.total_quantity <= 0
           OR v_item.total_quantity > 2147483647 THEN
            RAISE EXCEPTION 'Invalid product quantity';
        END IF;

        SELECT p.store_id, p.is_active, p.stock
        INTO v_product_store_id, v_product_active, v_current_stock
        FROM public.products p
        WHERE p.id = v_item.product_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Product not found: %', v_item.product_id;
        END IF;

        IF v_product_store_id <> v_store_id THEN
            RAISE EXCEPTION 'Order contains a product from another store';
        END IF;

        IF v_product_active IS NOT TRUE THEN
            RAISE EXCEPTION 'Product is inactive: %', v_item.product_id;
        END IF;

        IF v_current_stock < v_item.total_quantity THEN
            RAISE EXCEPTION 'Insufficient stock for product: %',
                v_item.product_id;
        END IF;

        v_new_stock := v_current_stock - v_item.total_quantity::integer;

        UPDATE public.products
        SET stock = v_new_stock
        WHERE id = v_item.product_id;

        -- Unique idempotency key prevents duplicate movement records.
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
            'OUT',
            -v_item.total_quantity::integer,
            'Stock deducted when seller accepted order',
            'order:' || p_order_id::text ||
                ':product:' || v_item.product_id::text || ':out'
        );
    END LOOP;

    -- Update order only after all stock operations succeed.
    UPDATE public.orders
    SET
        order_status = 'processing',
        stock_deducted = true,
        updated_at = now()
    WHERE id = p_order_id;

    RETURN jsonb_build_object(
        'success', true,
        'message', 'Order accepted and stock deducted',
        'order_id', p_order_id,
        'already_processed', false
    );
END;
$$;

-- Restrict execution to authenticated users.
REVOKE ALL ON FUNCTION public.accept_seller_order(uuid)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.accept_seller_order(uuid)
TO authenticated;
