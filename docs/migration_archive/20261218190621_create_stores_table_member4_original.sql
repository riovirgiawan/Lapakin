
CREATE TABLE public.stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id UUID NOT NULL UNIQUE
        REFERENCES public.profiles(id) ON DELETE RESTRICT,
    store_name TEXT NOT NULL
        CHECK (LENGTH(TRIM(store_name)) > 0),
    description TEXT,
    image_url TEXT,
    address TEXT NOT NULL
        CHECK (LENGTH(TRIM(address)) > 0),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    delivery_enabled BOOLEAN NOT NULL DEFAULT FALSE,
    base_delivery_fee NUMERIC(12, 2) NOT NULL DEFAULT 0,
    delivery_fee_per_km NUMERIC(12, 2) NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT stores_latitude_range CHECK (
        latitude IS NULL OR latitude BETWEEN -90 AND 90
    ),

    CONSTRAINT stores_longitude_range CHECK (
        longitude IS NULL OR longitude BETWEEN -180 AND 180
    ),

    CONSTRAINT stores_coordinates_pair CHECK (
        (latitude IS NULL AND longitude IS NULL)
        OR
        (latitude IS NOT NULL AND longitude IS NOT NULL)
    ),

    CONSTRAINT stores_base_delivery_fee_nonnegative CHECK (
        base_delivery_fee >= 0
    ),

    CONSTRAINT stores_delivery_fee_per_km_nonnegative CHECK (
        delivery_fee_per_km >= 0
    ),

    CONSTRAINT stores_delivery_requires_location CHECK (
        delivery_enabled = FALSE
        OR (
            latitude IS NOT NULL
            AND longitude IS NOT NULL
        )
    )
);

CREATE TRIGGER set_stores_updated_at
BEFORE UPDATE ON public.stores
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.stores ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.stores FROM anon, authenticated;

GRANT SELECT ON TABLE public.stores TO authenticated;

GRANT INSERT (
    owner_id,
    store_name,
    description,
    image_url,
    address,
    latitude,
    longitude,
    delivery_enabled,
    base_delivery_fee,
    delivery_fee_per_km
)
ON TABLE public.stores
TO authenticated;

GRANT UPDATE (
    store_name,
    description,
    image_url,
    address,
    latitude,
    longitude,
    delivery_enabled,
    base_delivery_fee,
    delivery_fee_per_km
)
ON TABLE public.stores
TO authenticated;

CREATE POLICY "Sellers can view own store"
ON public.stores
FOR SELECT
TO authenticated
USING (
    owner_id = auth.uid()
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can create own store"
ON public.stores
FOR INSERT
TO authenticated
WITH CHECK (
    owner_id = auth.uid()
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can update own store"
ON public.stores
FOR UPDATE
TO authenticated
USING (
    owner_id = auth.uid()
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
)
WITH CHECK (
    owner_id = auth.uid()
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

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
FROM public.stores;

GRANT SELECT ON public.public_stores TO anon, authenticated;
