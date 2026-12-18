
-- Lapakin
-- Migration: Add Member 4 store features to Member 3 stores table.
-- This migration extends the existing stores table.
-- It does not create a second stores table.

ALTER TABLE public.stores
    ADD COLUMN IF NOT EXISTS image_url TEXT,
    ADD COLUMN IF NOT EXISTS base_delivery_fee NUMERIC(12, 2)
        NOT NULL DEFAULT 0;

-- Additional validations from Member 4.
-- NOT VALID avoids failing immediately because of existing records.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'stores_store_name_not_empty'
          AND conrelid = 'public.stores'::regclass
    ) THEN
        ALTER TABLE public.stores
            ADD CONSTRAINT stores_store_name_not_empty
            CHECK (LENGTH(TRIM(store_name)) > 0) NOT VALID;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'stores_address_not_empty'
          AND conrelid = 'public.stores'::regclass
    ) THEN
        ALTER TABLE public.stores
            ADD CONSTRAINT stores_address_not_empty
            CHECK (LENGTH(TRIM(address)) > 0) NOT VALID;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'stores_base_delivery_fee_nonnegative'
          AND conrelid = 'public.stores'::regclass
    ) THEN
        ALTER TABLE public.stores
            ADD CONSTRAINT stores_base_delivery_fee_nonnegative
            CHECK (base_delivery_fee >= 0) NOT VALID;
    END IF;
END;
$$;

-- Extend Member 3 column privileges for the new fields.
GRANT INSERT (image_url, base_delivery_fee)
ON TABLE public.stores
TO authenticated;

GRANT UPDATE (image_url, base_delivery_fee)
ON TABLE public.stores
TO authenticated;

-- Public store catalog, including Member 4 additions.
CREATE OR REPLACE VIEW public.public_stores AS
SELECT
    id,
    store_name,
    description,
    image_url,
    address,
    latitude,
    longitude,
    delivery_enabled,
    base_delivery_fee,
    delivery_fee_per_km,
    created_at,
    updated_at
FROM public.stores
WHERE is_active = TRUE;

GRANT SELECT ON public.public_stores TO anon, authenticated;
