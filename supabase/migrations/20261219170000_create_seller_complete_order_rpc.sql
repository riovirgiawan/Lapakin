
-- T19: Seller completes a paid order.

CREATE OR REPLACE FUNCTION public.complete_seller_order(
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
    v_payment_status text;
    v_stock_deducted boolean;
    v_fulfillment_method text;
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
        RAISE EXCEPTION 'Only sellers can complete orders';
    END IF;

    -- Lock the order.
    SELECT
        o.store_id,
        o.order_status,
        o.payment_status,
        o.stock_deducted,
        o.fulfillment_method
    INTO
        v_store_id,
        v_order_status,
        v_payment_status,
        v_stock_deducted,
        v_fulfillment_method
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

    -- Idempotent retry.
    IF v_order_status = 'completed' THEN
        RETURN jsonb_build_object(
            'success', true,
            'message', 'Order was already completed',
            'order_id', p_order_id,
            'already_completed', true
        );
    END IF;

    IF v_order_status = 'cancelled' THEN
        RAISE EXCEPTION 'Cancelled orders cannot be completed';
    END IF;

    -- Payment must be confirmed first.
    IF v_payment_status IS DISTINCT FROM 'paid' THEN
        RAISE EXCEPTION
            'Order payment must be confirmed before completion';
    END IF;

    -- Stock must have been deducted.
    IF v_stock_deducted IS DISTINCT FROM true THEN
        RAISE EXCEPTION
            'Order stock must be deducted before completion';
    END IF;

    -- Validate fulfillment-specific state.
    IF v_fulfillment_method = 'pickup' THEN
        IF v_order_status <> 'ready_for_pickup' THEN
            RAISE EXCEPTION
                'Pickup order must be ready for pickup before completion';
        END IF;
    ELSIF v_fulfillment_method = 'delivery' THEN
        IF v_order_status <> 'in_delivery' THEN
            RAISE EXCEPTION
                'Delivery order must be in delivery before completion';
        END IF;
    ELSE
        RAISE EXCEPTION 'Unsupported fulfillment method';
    END IF;

    -- Complete order.
    UPDATE public.orders
    SET
        order_status = 'completed',
        updated_at = now()
    WHERE id = p_order_id;

    RETURN jsonb_build_object(
        'success', true,
        'message', 'Order completed successfully',
        'order_id', p_order_id,
        'already_completed', false
    );
END;
$$;

REVOKE ALL ON FUNCTION public.complete_seller_order(uuid)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.complete_seller_order(uuid)
TO authenticated;
