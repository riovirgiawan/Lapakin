
-- T19: Seller confirms payment for an order.

CREATE OR REPLACE FUNCTION public.confirm_seller_payment(
    p_order_id UUID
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
    v_payment_method TEXT;
BEGIN
    v_user_id := auth.uid();

    -- Require authentication.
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
        RAISE EXCEPTION 'Only sellers can confirm payment';
    END IF;

    -- Lock the order.
    SELECT
        o.store_id,
        o.order_status,
        o.payment_status,
        o.payment_method
    INTO
        v_store_id,
        v_order_status,
        v_payment_status,
        v_payment_method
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

    -- Reject cancelled orders.
    IF v_order_status = 'cancelled' THEN
        RAISE EXCEPTION 'Cancelled orders cannot be paid';
    END IF;

    -- Idempotent retry for an already paid order.
    IF v_payment_status = 'paid' THEN
        RETURN jsonb_build_object(
            'success', true,
            'message', 'Payment was already confirmed',
            'order_id', p_order_id,
            'already_confirmed', true
        );
    END IF;

    IF v_payment_status IS DISTINCT FROM 'unpaid' THEN
        RAISE EXCEPTION 'Invalid payment status';
    END IF;

    -- Payment can only be confirmed after stock deduction.
    IF NOT EXISTS (
        SELECT 1
        FROM public.orders o
        WHERE o.id = p_order_id
          AND o.stock_deducted = true
    ) THEN
        RAISE EXCEPTION
            'Payment cannot be confirmed before stock deduction';
    END IF;

    -- Only active fulfillment orders can receive payment confirmation.
    IF v_order_status NOT IN (
        'processing',
        'ready_for_pickup',
        'in_delivery'
    ) THEN
        RAISE EXCEPTION
            'Payment cannot be confirmed in the current order state';
    END IF;

    -- Validate supported payment method.
    IF v_payment_method NOT IN ('cash', 'cod') THEN
        RAISE EXCEPTION 'Unsupported payment method';
    END IF;

    -- Confirm payment.
    UPDATE public.orders
    SET
        payment_status = 'paid',
        updated_at = NOW()
    WHERE id = p_order_id;

    RETURN jsonb_build_object(
        'success', true,
        'message', 'Payment confirmed successfully',
        'order_id', p_order_id,
        'already_confirmed', false
    );

END;
$$;


-- Restrict execution permissions.
REVOKE ALL ON FUNCTION public.confirm_seller_payment(UUID)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.confirm_seller_payment(UUID)
TO authenticated;

