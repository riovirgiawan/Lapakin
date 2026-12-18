ALTER TABLE public.products
    ADD COLUMN IF NOT EXISTS category TEXT,
    ADD COLUMN IF NOT EXISTS image_url TEXT,
    ADD COLUMN IF NOT EXISTS cost_price NUMERIC(12, 2)
        NOT NULL DEFAULT 0;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'products_cost_price_nonnegative'
          AND conrelid = 'public.products'::regclass
    ) THEN
        ALTER TABLE public.products
            ADD CONSTRAINT products_cost_price_nonnegative
            CHECK (cost_price >= 0) NOT VALID;
    END IF;
END;
$$;

GRANT INSERT (category, image_url, cost_price)
ON TABLE public.products TO authenticated;

GRANT UPDATE (category, image_url, cost_price)
ON TABLE public.products TO authenticated;