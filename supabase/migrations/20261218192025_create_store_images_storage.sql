
INSERT INTO storage.buckets (
    id,
    name,
    public,
    file_size_limit,
    allowed_mime_types
)
VALUES (
    'store-images',
    'store-images',
    TRUE,
    5242880,
    ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id)
DO UPDATE SET
    public = EXCLUDED.public,
    file_size_limit = EXCLUDED.file_size_limit,
    allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "Sellers can upload own store images"
ON storage.objects;

DROP POLICY IF EXISTS "Sellers can view own store images"
ON storage.objects;

DROP POLICY IF EXISTS "Sellers can update own store images"
ON storage.objects;

DROP POLICY IF EXISTS "Sellers can delete own store images"
ON storage.objects;

CREATE POLICY "Sellers can upload own store images"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'store-images'
    AND (storage.foldername(name))[1] = auth.uid()::text
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can view own store images"
ON storage.objects
FOR SELECT
TO authenticated
USING (
    bucket_id = 'store-images'
    AND (storage.foldername(name))[1] = auth.uid()::text
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can update own store images"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
    bucket_id = 'store-images'
    AND (storage.foldername(name))[1] = auth.uid()::text
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
)
WITH CHECK (
    bucket_id = 'store-images'
    AND (storage.foldername(name))[1] = auth.uid()::text
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);

CREATE POLICY "Sellers can delete own store images"
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'store-images'
    AND (storage.foldername(name))[1] = auth.uid()::text
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);
