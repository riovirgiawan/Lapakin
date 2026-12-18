
CREATE TABLE IF NOT EXISTS public.cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    buyer_id UUID NOT NULL
        REFERENCES public.profiles(id)
        ON DELETE CASCADE,

    product_id UUID NOT NULL
        REFERENCES public.products(id)
        ON DELETE CASCADE,

    quantity INTEGER NOT NULL
        CHECK (quantity >= 1),

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT cart_items_buyer_product_unique
        UNIQUE (buyer_id, product_id)
);

CREATE INDEX IF NOT EXISTS idx_cart_items_buyer_id
    ON public.cart_items(buyer_id);

CREATE INDEX IF NOT EXISTS idx_cart_items_product_id
    ON public.cart_items(product_id);

ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;


-- BUYER: membaca keranjang sendiri.
CREATE POLICY "Buyer can read own cart"
ON public.cart_items
FOR SELECT
TO authenticated
USING (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'buyer'
    )
);


-- BUYER: menambahkan item ke keranjang sendiri.
CREATE POLICY "Buyer can insert own cart"
ON public.cart_items
FOR INSERT
TO authenticated
WITH CHECK (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'buyer'
    )
);


-- BUYER: mengubah jumlah item keranjang sendiri.
CREATE POLICY "Buyer can update own cart"
ON public.cart_items
FOR UPDATE
TO authenticated
USING (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'buyer'
    )
)
WITH CHECK (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'buyer'
    )
);


-- BUYER: menghapus item keranjang sendiri.
CREATE POLICY "Buyer can delete own cart"
ON public.cart_items
FOR DELETE
TO authenticated
USING (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'buyer'
    )
);


-- Atomic merge keranjang Guest ke keranjang Buyer.
CREATE OR REPLACE FUNCTION public.merge_guest_cart(p_items JSONB)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    current_buyer UUID;
BEGIN
    current_buyer := auth.uid();

    IF current_buyer IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login.';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = current_buyer
          AND p.role = 'buyer'
    ) THEN
        RAISE EXCEPTION 'Hanya Buyer yang dapat menggabungkan keranjang.';
    END IF;

    IF jsonb_typeof(p_items) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION 'Format keranjang tidak valid.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM jsonb_to_recordset(p_items)
            AS item(product_id UUID, quantity INTEGER)
        WHERE item.product_id IS NULL
           OR item.quantity IS NULL
           OR item.quantity < 1
    ) THEN
        RAISE EXCEPTION 'Data produk atau jumlah keranjang tidak valid.';
    END IF;

    INSERT INTO public.cart_items (
        buyer_id,
        product_id,
        quantity,
        updated_at
    )
    SELECT
        current_buyer,
        item.product_id,
        item.quantity,
        now()
    FROM jsonb_to_recordset(p_items)
        AS item(product_id UUID, quantity INTEGER)
    ON CONFLICT (buyer_id, product_id)
    DO UPDATE SET
        quantity = public.cart_items.quantity + EXCLUDED.quantity,
        updated_at = now();
END;
$$;

REVOKE ALL
ON FUNCTION public.merge_guest_cart(JSONB)
FROM PUBLIC;

GRANT EXECUTE
ON FUNCTION public.merge_guest_cart(JSONB)
TO authenticated;
