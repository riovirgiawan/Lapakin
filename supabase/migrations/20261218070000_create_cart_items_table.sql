
-- =========================================================
-- LAPAKIN - T08
-- Migration: Buyer Cart Items
-- =========================================================


-- =========================================================
-- 1. CREATE TABLE
-- =========================================================

CREATE TABLE public.cart_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    buyer_id UUID NOT NULL
        REFERENCES public.profiles(id)
        ON DELETE CASCADE,

    product_id UUID NOT NULL
        REFERENCES public.products(id)
        ON DELETE CASCADE,

    quantity INTEGER NOT NULL DEFAULT 1
        CHECK (quantity >= 1),

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT cart_items_buyer_product_unique
        UNIQUE (buyer_id, product_id)
);


-- =========================================================
-- 2. INDEX
-- =========================================================

CREATE INDEX idx_cart_items_buyer_id
    ON public.cart_items(buyer_id);

CREATE INDEX idx_cart_items_product_id
    ON public.cart_items(product_id);


-- =========================================================
-- 3. UPDATED_AT TRIGGER
-- =========================================================

CREATE OR REPLACE FUNCTION public.set_cart_items_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE TRIGGER cart_items_updated_at
BEFORE UPDATE ON public.cart_items
FOR EACH ROW
EXECUTE FUNCTION public.set_cart_items_updated_at();


-- =========================================================
-- 4. ENABLE ROW LEVEL SECURITY
-- =========================================================

ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;


-- =========================================================
-- 5. TABLE PRIVILEGES
-- =========================================================

REVOKE ALL
ON TABLE public.cart_items
FROM anon, authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE public.cart_items
TO authenticated;


-- =========================================================
-- 6. SELECT POLICY
-- Buyer hanya dapat melihat keranjang sendiri.
-- =========================================================

CREATE POLICY "Buyer can view own cart"
ON public.cart_items
FOR SELECT
TO authenticated
USING (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = (SELECT auth.uid())
          AND profiles.role = 'buyer'
    )
);


-- =========================================================
-- 7. INSERT POLICY
-- Buyer hanya dapat menambahkan item ke keranjang sendiri.
-- =========================================================

CREATE POLICY "Buyer can insert own cart"
ON public.cart_items
FOR INSERT
TO authenticated
WITH CHECK (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = (SELECT auth.uid())
          AND profiles.role = 'buyer'
    )
);


-- =========================================================
-- 8. UPDATE POLICY
-- Buyer hanya dapat mengubah keranjang sendiri.
-- =========================================================

CREATE POLICY "Buyer can update own cart"
ON public.cart_items
FOR UPDATE
TO authenticated
USING (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = (SELECT auth.uid())
          AND profiles.role = 'buyer'
    )
)
WITH CHECK (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = (SELECT auth.uid())
          AND profiles.role = 'buyer'
    )
);


-- =========================================================
-- 9. DELETE POLICY
-- Buyer hanya dapat menghapus item keranjang sendiri.
-- =========================================================

CREATE POLICY "Buyer can delete own cart"
ON public.cart_items
FOR DELETE
TO authenticated
USING (
    buyer_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = (SELECT auth.uid())
          AND profiles.role = 'buyer'
    )
);


-- =========================================================
-- 10. MERGE GUEST CART RPC
--
-- Menggabungkan keranjang lokal Guest ke keranjang Buyer.
-- Produk yang sama dijumlahkan kuantitasnya.
-- Seluruh operasi INSERT berada dalam satu transaksi RPC.
-- =========================================================

CREATE OR REPLACE FUNCTION public.merge_guest_cart(
    p_items JSONB
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
DECLARE
    v_buyer_id UUID;
BEGIN

    -- Memastikan pengguna sudah login.
    v_buyer_id := auth.uid();

    IF v_buyer_id IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login.';
    END IF;


    -- Memastikan pengguna merupakan Buyer.
    IF NOT EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE id = v_buyer_id
          AND role = 'buyer'
    ) THEN
        RAISE EXCEPTION
            'Hanya Buyer yang dapat menggabungkan keranjang.';
    END IF;


    -- Memastikan format data berupa JSON array.
    IF jsonb_typeof(p_items) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION 'Format keranjang tidak valid.';
    END IF;


    -- Memastikan setiap produk memiliki ID dan kuantitas valid.
    IF EXISTS (
        SELECT 1
        FROM jsonb_to_recordset(p_items)
        AS item(
            product_id UUID,
            quantity INTEGER
        )
        WHERE item.product_id IS NULL
           OR item.quantity IS NULL
           OR item.quantity < 1
    ) THEN
        RAISE EXCEPTION
            'Data produk atau jumlah tidak valid.';
    END IF;


    -- Menggabungkan item dengan product_id yang sama.
    -- Jika sudah ada di keranjang Buyer, kuantitas dijumlahkan.
    INSERT INTO public.cart_items (
        buyer_id,
        product_id,
        quantity
    )
    SELECT
        v_buyer_id,
        item.product_id,
        SUM(item.quantity)::INTEGER
    FROM jsonb_to_recordset(p_items)
    AS item(
        product_id UUID,
        quantity INTEGER
    )
    GROUP BY item.product_id

    ON CONFLICT (buyer_id, product_id)
    DO UPDATE SET
        quantity = public.cart_items.quantity
                   + EXCLUDED.quantity,
        updated_at = NOW();

END;
$$;


-- =========================================================
-- 11. RPC PERMISSIONS
-- Hanya pengguna authenticated yang dapat memanggil RPC.
-- Validasi role Buyer tetap dilakukan di dalam fungsi.
-- =========================================================

REVOKE ALL
ON FUNCTION public.merge_guest_cart(JSONB)
FROM PUBLIC;

REVOKE ALL
ON FUNCTION public.merge_guest_cart(JSONB)
FROM anon;

GRANT EXECUTE
ON FUNCTION public.merge_guest_cart(JSONB)
TO authenticated;


-- =========================================================
-- END OF T08 MIGRATION
-- =========================================================
