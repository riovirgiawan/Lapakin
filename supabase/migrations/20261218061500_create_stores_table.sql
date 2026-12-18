
-- =========================================================
-- Lapakin
-- Migration: Create stores table and access policies
-- =========================================================

CREATE TABLE public.stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    owner_id UUID NOT NULL UNIQUE
        REFERENCES public.profiles(id)
        ON DELETE RESTRICT,

    store_name TEXT NOT NULL,
    description TEXT,
    address TEXT NOT NULL,

    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,

    delivery_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    delivery_fee_per_km NUMERIC,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    -- Koordinat harus diisi berpasangan dan berada
    -- dalam rentang geografis yang valid.
    CONSTRAINT stores_valid_coordinates CHECK (
        (
            latitude IS NULL
            AND longitude IS NULL
        )
        OR (
            latitude BETWEEN -90 AND 90
            AND longitude BETWEEN -180 AND 180
        )
    ),

    -- Tarif tidak boleh negatif.
    CONSTRAINT stores_valid_delivery_fee CHECK (
        delivery_fee_per_km IS NULL
        OR delivery_fee_per_km >= 0
    ),

    -- Delivery memerlukan koordinat dan tarif yang valid.
    CONSTRAINT stores_delivery_requirements CHECK (
        delivery_enabled = FALSE
        OR (
            latitude IS NOT NULL
            AND longitude IS NOT NULL
            AND delivery_fee_per_km IS NOT NULL
        )
    )
);

-- Index untuk pencarian warung aktif berdasarkan nama.
CREATE INDEX idx_stores_active_store_name
    ON public.stores (store_name)
    WHERE is_active = TRUE;

-- =========================================================
-- Updated at trigger
-- =========================================================

CREATE OR REPLACE FUNCTION public.set_stores_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_stores_updated_at
BEFORE UPDATE ON public.stores
FOR EACH ROW
EXECUTE FUNCTION public.set_stores_updated_at();

-- =========================================================
-- Row Level Security
-- =========================================================

ALTER TABLE public.stores ENABLE ROW LEVEL SECURITY;

-- Guest dan pengguna login dapat melihat warung aktif.
CREATE POLICY "Public can view active stores"
ON public.stores
FOR SELECT
TO anon, authenticated
USING (
    is_active = TRUE
);

-- Seller pemilik tetap dapat melihat warungnya sendiri,
-- termasuk ketika warung sedang dinonaktifkan.
CREATE POLICY "Seller can view own store"
ON public.stores
FOR SELECT
TO authenticated
USING (
    owner_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'seller'
    )
);

-- Seller hanya boleh membuat satu warung atas profilnya.
CREATE POLICY "Seller can insert own store"
ON public.stores
FOR INSERT
TO authenticated
WITH CHECK (
    owner_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'seller'
    )
);

-- Seller hanya dapat memperbarui warung miliknya sendiri.
CREATE POLICY "Seller can update own store"
ON public.stores
FOR UPDATE
TO authenticated
USING (
    owner_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'seller'
    )
)
WITH CHECK (
    owner_id = (SELECT auth.uid())
    AND EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'seller'
    )
);

-- =========================================================
-- Table privileges
-- =========================================================

REVOKE ALL ON TABLE public.stores FROM anon, authenticated;

-- Katalog publik hanya memiliki akses SELECT.
GRANT SELECT ON TABLE public.stores TO anon, authenticated;

-- Seller dapat membuat warung tanpa mengatur ID dan timestamp.
GRANT INSERT (
    owner_id,
    store_name,
    description,
    address,
    latitude,
    longitude,
    delivery_enabled,
    delivery_fee_per_km,
    is_active
)
ON TABLE public.stores
TO authenticated;

-- Seller dapat mengubah informasi dan status warung,
-- tetapi tidak dapat mengganti owner_id atau id.
GRANT UPDATE (
    store_name,
    description,
    address,
    latitude,
    longitude,
    delivery_enabled,
    delivery_fee_per_km,
    is_active
)
ON TABLE public.stores
TO authenticated;

-- Tidak memberikan hak DELETE kepada pengguna aplikasi.
