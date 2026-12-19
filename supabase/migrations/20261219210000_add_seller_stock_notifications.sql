-- ============================================================
-- SELLER STOCK NOTIFICATIONS (STOK MENIPIS = 1 & STOK HABIS = 0)
-- LAPAKIN - SUPABASE + POSTGRESQL + REALTIME
-- ============================================================

-- 1. Extend public.notifications for product stock alerts
ALTER TABLE public.notifications
    ALTER COLUMN order_id DROP NOT NULL;

ALTER TABLE public.notifications
    ADD COLUMN IF NOT EXISTS product_id uuid
        REFERENCES public.products(id)
        ON DELETE CASCADE,
    ADD COLUMN IF NOT EXISTS product_name text;

-- 2. Indexes for seller stock notifications and idempotency
CREATE UNIQUE INDEX IF NOT EXISTS notifications_product_event_uidx
ON public.notifications (product_id, event_key)
WHERE product_id IS NOT NULL;

CREATE INDEX IF NOT EXISTS notifications_user_product_created_idx
ON public.notifications (user_id, product_id, created_at DESC)
WHERE product_id IS NOT NULL;

-- 3. Trigger function for product stock transitions
CREATE OR REPLACE FUNCTION public.handle_seller_stock_notifications()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_owner_id uuid;
    v_title text;
    v_message text;
    v_event_key text;
    v_tx_id text;
BEGIN
    IF TG_OP <> 'UPDATE' THEN
        RETURN NEW;
    END IF;

    -- Only process actual stock changes
    IF NEW.stock IS NOT DISTINCT FROM OLD.stock THEN
        RETURN NEW;
    END IF;

    v_tx_id := pg_catalog.txid_current()::text;

    -- Transition from > 1 to 1 -> Stok Menipis
    IF COALESCE(OLD.stock, 0) > 1 AND NEW.stock = 1 THEN
        v_title := 'Stok Menipis';
        v_message := 'Stok produk ' || NEW.product_name || ' tersisa 1.';
        v_event_key := 'stock_low:' || v_tx_id;
    -- Transition from > 0 to 0 -> Stok Habis
    ELSIF COALESCE(OLD.stock, 0) > 0 AND NEW.stock = 0 THEN
        v_title := 'Stok Habis';
        v_message := 'Stok produk ' || NEW.product_name || ' sudah habis.';
        v_event_key := 'stock_empty:' || v_tx_id;
    ELSE
        RETURN NEW;
    END IF;

    -- Resolve store owner (Seller)
    SELECT s.owner_id
    INTO v_owner_id
    FROM public.stores s
    WHERE s.id = NEW.store_id;

    IF v_owner_id IS NULL THEN
        RETURN NEW;
    END IF;

    INSERT INTO public.notifications (
        user_id,
        order_id,
        product_id,
        product_name,
        title,
        message,
        event_key
    )
    VALUES (
        v_owner_id,
        NULL,
        NEW.id,
        NEW.product_name,
        v_title,
        v_message,
        v_event_key
    )
    ON CONFLICT (product_id, event_key)
    WHERE product_id IS NOT NULL
    DO NOTHING;

    RETURN NEW;
END;
$$;

ALTER FUNCTION public.handle_seller_stock_notifications()
OWNER TO postgres;

REVOKE EXECUTE
ON FUNCTION public.handle_seller_stock_notifications()
FROM PUBLIC, anon, authenticated;

-- 4. Attach trigger to public.products
DROP TRIGGER IF EXISTS trg_products_stock_notifications
ON public.products;

CREATE TRIGGER trg_products_stock_notifications
AFTER UPDATE OF stock
ON public.products
FOR EACH ROW
EXECUTE FUNCTION public.handle_seller_stock_notifications();

