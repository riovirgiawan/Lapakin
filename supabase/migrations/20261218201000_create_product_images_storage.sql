
INSERT INTO storage.buckets (
    id,
    name,
    public,
    file_size_limit,
    allowed_mime_types
)
VALUES (
    'product-images',
    'product-images',
    TRUE,
    5242880,
    ARRAY['image/jpeg', 'image/png']
)
ON CONFLICT (id)
DO UPDATE SET
    public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "Sellers can upload own product images"
ON storage.objects;

DROP POLICY IF EXISTS "Sellers can view own product images"
ON storage.objects;

DROP POLICY IF EXISTS "Sellers can delete own product images"
ON storage.objects;

CREATE POLICY "Sellers can upload own product images"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'product-images'
    AND EXISTS (
        SELECT 1
        FROM public.products AS p
        JOIN public.stores AS s
            ON s.id = p.store_id
        WHERE s.id::text = (storage.foldername(name))[1]
        AND p.id::text = (storage.foldername(name))[2]
        AND s.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can view own product images"
ON storage.objects
FOR SELECT
TO authenticated
USING (
    bucket_id = 'product-images'
    AND EXISTS (
        SELECT 1
        FROM public.products AS p
        JOIN public.stores AS s
            ON s.id = p.store_id
        WHERE s.id::text = (storage.foldername(name))[1]
        AND p.id::text = (storage.foldername(name))[2]
        AND s.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can delete own product images"
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'product-images'
    AND EXISTS (
        SELECT 1
        FROM public.stores AS s
        WHERE s.id::text = (storage.foldername(name))[1]
        AND s.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);
