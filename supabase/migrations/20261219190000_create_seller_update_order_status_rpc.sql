
-- T19: Seller order status transition RPC.

CREATE OR REPLACE FUNCTION public.update_seller_order_status(
    p_order_id UUID,
    p_target_status TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
    v_role TEXT;
    v_store_owner UUID;
    v_fulfillment TEXT;
    v_current_status TEXT;
BEGIN
    v_user_id := auth.uid();

    -- Require authentication.
    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    -- Verify seller role.
    SELECT p.role
    INTO v_role
    FROM public.profiles p
    WHERE p.id = v_user_id;

    IF v_role IS DISTINCT FROM 'seller' THEN
        RAISE EXCEPTION
            'Only sellers can update order status';
    END IF;

    -- Validate target status, including NULL.
    IF p_target_status IS NULL
       OR p_target_status NOT IN (
           'ready_for_pickup',
           'in_delivery'
       ) THEN
        RAISE EXCEPTION 'Invalid target order status';
    END IF;

    -- Lock order and retrieve store ownership.
    SELECT
        o.fulfillment_method,
        o.order_status,
        s.owner_id
    INTO
        v_fulfillment,
        v_current_status,
        v_store_owner
    FROM public.orders o
    JOIN public.stores s
        ON s.id = o.store_id
    WHERE o.id = p_order_id
    FOR UPDATE OF o;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Order not found';
    END IF;

    -- Verify store ownership.
    IF v_store_owner IS DISTINCT FROM v_user_id THEN
        RAISE EXCEPTION 'You do not own this order';
    END IF;

    -- Idempotent retry.
    IF v_current_status = p_target_status THEN
        RETURN;
    END IF;

    -- Only processing orders can change fulfillment status.
    IF v_current_status <> 'processing' THEN
        RAISE EXCEPTION
            'Order is not in processing status';
    END IF;

    -- Validate fulfillment method.
    IF v_fulfillment = 'pickup'
       AND p_target_status <> 'ready_for_pickup' THEN
        RAISE EXCEPTION
            'Pickup orders must be marked ready for pickup';
    END IF;

    IF v_fulfillment = 'delivery'
       AND p_target_status <> 'in_delivery' THEN
        RAISE EXCEPTION
            'Delivery orders must be marked in delivery';
    END IF;

    -- Update order status.
    UPDATE public.orders
    SET
        order_status = p_target_status,
        updated_at = pg_catalog.now()
    WHERE id = p_order_id;

END;
$$;


-- =========================================================
-- RPC PERMISSIONS
-- =========================================================

REVOKE ALL ON FUNCTION public.update_seller_order_status(
    UUID,
    TEXT
)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.update_seller_order_status(
    UUID,
    TEXT
)
TO authenticated;
