
-- T19: Transaction foundation for Lapakin

-- 1. Checkout groups
CREATE TABLE public.checkout_groups (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    buyer_id uuid NOT NULL REFERENCES public.profiles(id),
    created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.checkout_groups ENABLE ROW LEVEL SECURITY;

CREATE POLICY checkout_groups_select_own
ON public.checkout_groups
FOR SELECT
TO authenticated
USING (buyer_id = auth.uid());

-- 2. Link orders to checkout groups
ALTER TABLE public.orders
ADD CONSTRAINT orders_checkout_group_id_fkey
FOREIGN KEY (checkout_group_id)
REFERENCES public.checkout_groups(id);

-- 3. Link stock movements to orders
ALTER TABLE public.stock_movements
ADD CONSTRAINT stock_movements_order_id_fkey
FOREIGN KEY (order_id)
REFERENCES public.orders(id);

-- 4. Idempotency key
ALTER TABLE public.stock_movements
ADD COLUMN idempotency_key text;

CREATE UNIQUE INDEX stock_movements_idempotency_key_uidx
ON public.stock_movements(idempotency_key)
WHERE idempotency_key IS NOT NULL;

-- 5. Expand supported order statuses
ALTER TABLE public.orders
DROP CONSTRAINT orders_order_status_check;

ALTER TABLE public.orders
ADD CONSTRAINT orders_order_status_check
CHECK (
    order_status IN (
        'pending',
        'processing',
        'ready_for_pickup',
        'in_delivery',
        'completed',
        'cancelled'
    )
);
