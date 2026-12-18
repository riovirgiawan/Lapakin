
CREATE TABLE public.products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    store_id UUID NOT NULL REFERENCES public.stores(id) ON DELETE RESTRICT,
    product_name TEXT NOT NULL CHECK (LENGTH(TRIM(product_name)) > 0),
    description TEXT,
    category TEXT,
    image_url TEXT,
    cost_price NUMERIC(12, 2) NOT NULL CHECK (cost_price >= 0),
    selling_price NUMERIC(12, 2) NOT NULL CHECK (selling_price >= 0),
    stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
    min_stock INTEGER NOT NULL DEFAULT 0 CHECK (min_stock >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX products_store_id_created_at_idx
ON public.products (store_id, created_at DESC);

CREATE TRIGGER set_products_updated_at
BEFORE UPDATE ON public.products
FOR EACH ROW
EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.products FROM PUBLIC, anon, authenticated;

GRANT SELECT, DELETE
ON TABLE public.products
TO authenticated;

GRANT INSERT (
    store_id,
    product_name,
    description,
    category,
    image_url,
    cost_price,
    selling_price,
    min_stock,
    is_active
)
ON TABLE public.products
TO authenticated;
GRANT UPDATE (
    product_name,
    description,
    category,
    image_url,
    cost_price,
    selling_price,
    min_stock,
    is_active
)
ON TABLE public.products
TO authenticated;

CREATE POLICY "Sellers can view own products"
ON public.products
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.stores
        WHERE stores.id = products.store_id
        AND stores.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can insert own products"
ON public.products
FOR INSERT
TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.stores
        WHERE stores.id = products.store_id
        AND stores.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can update own products"
ON public.products
FOR UPDATE
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.stores
        WHERE stores.id = products.store_id
        AND stores.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.stores
        WHERE stores.id = products.store_id
        AND stores.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can delete own products"
ON public.products
FOR DELETE
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.stores
        WHERE stores.id = products.store_id
        AND stores.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE OR REPLACE VIEW public.public_products
WITH (security_barrier = true)
AS
SELECT
    id,
    store_id,
    product_name,
    description,
    category,
    image_url,
    selling_price,
    stock,
    is_active,
    created_at,
    updated_at
FROM public.products
WHERE is_active = TRUE;

REVOKE ALL ON public.public_products FROM PUBLIC;

GRANT SELECT ON public.public_products TO anon, authenticated;
