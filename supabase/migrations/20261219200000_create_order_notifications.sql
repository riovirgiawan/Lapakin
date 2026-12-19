
-- ============================================================
-- BUYER ORDER STATUS NOTIFICATIONS
-- LAPAKIN
-- SUPABASE + POSTGRESQL + REALTIME
-- ============================================================


-- ============================================================
-- 1. CREATE NOTIFICATIONS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS public.notifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),

    user_id uuid NOT NULL
        REFERENCES public.profiles(id)
        ON DELETE CASCADE,

    order_id uuid NOT NULL
        REFERENCES public.orders(id)
        ON DELETE CASCADE,

    title text NOT NULL,
    message text NOT NULL,
    event_key text NOT NULL,

    is_read boolean NOT NULL DEFAULT false,

    created_at timestamptz NOT NULL DEFAULT now()
);


-- ============================================================
-- 2. CREATE INDEXES
-- ============================================================

-- Prevent duplicate notifications for the same order and event

CREATE UNIQUE INDEX IF NOT EXISTS notifications_order_event_uidx
ON public.notifications (order_id, event_key);


-- Improve notification queries

CREATE INDEX IF NOT EXISTS notifications_user_created_idx
ON public.notifications (user_id, is_read, created_at DESC);


-- ============================================================
-- 3. ENABLE ROW LEVEL SECURITY
-- ============================================================

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;


-- ============================================================
-- 4. RLS POLICIES
-- ============================================================

-- SELECT: Buyer can only read their own notifications

DROP POLICY IF EXISTS notifications_select_own
ON public.notifications;

CREATE POLICY notifications_select_own
ON public.notifications
FOR SELECT
TO authenticated
USING (
    user_id = (SELECT auth.uid())
);


-- UPDATE: Buyer can only update their own notifications

DROP POLICY IF EXISTS notifications_update_own
ON public.notifications;

CREATE POLICY notifications_update_own
ON public.notifications
FOR UPDATE
TO authenticated
USING (
    user_id = (SELECT auth.uid())
)
WITH CHECK (
    user_id = (SELECT auth.uid())
);


-- ============================================================
-- 5. RESTRICT NOTIFICATION PERMISSIONS
-- ============================================================

-- Remove existing table-level permissions

REVOKE ALL ON TABLE public.notifications
FROM anon, authenticated;


-- Allow authenticated users to read notifications

GRANT SELECT ON TABLE public.notifications
TO authenticated;


-- Allow authenticated users to update ONLY is_read

GRANT UPDATE (is_read)
ON TABLE public.notifications
TO authenticated;


-- ============================================================
-- 6. CREATE TRIGGER FUNCTION
-- ============================================================

CREATE OR REPLACE FUNCTION public.handle_order_status_notifications()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$

DECLARE
    v_title text;
    v_message text;
    v_event_key text;
    v_reason text;

BEGIN

    -- ========================================================
    -- HANDLE NEW ORDER
    -- ========================================================

    IF TG_OP = 'INSERT' THEN

        INSERT INTO public.notifications (
            user_id,
            order_id,
            title,
            message,
            event_key
        )
        VALUES (
            NEW.buyer_id,
            NEW.id,
            'Pesanan Dibuat',
            'Pesanan kamu berhasil dibuat dan sedang menunggu konfirmasi Seller.',
            'order_created'
        )
        ON CONFLICT (order_id, event_key) DO NOTHING;

        RETURN NEW;

    END IF;


    -- ========================================================
    -- HANDLE ORDER UPDATE
    -- ========================================================

    IF TG_OP = 'UPDATE' THEN


        -- ====================================================
        -- HANDLE ORDER STATUS TRANSITIONS
        -- ====================================================

        IF NEW.order_status IS DISTINCT FROM OLD.order_status THEN

            v_event_key :=
                'order_status:' ||
                LOWER(COALESCE(NEW.order_status, ''));


            CASE LOWER(COALESCE(NEW.order_status, ''))

                WHEN 'processing' THEN

                    v_title := 'Pesanan Dikonfirmasi';

                    v_message :=
                        'Pesanan kamu telah dikonfirmasi dan sedang diproses Seller.';


                WHEN 'ready_for_pickup' THEN

                    v_title := 'Pesanan Siap Diambil';

                    v_message :=
                        'Pesanan kamu sudah siap diambil di toko.';


                WHEN 'in_delivery' THEN

                    v_title := 'Pesanan Sedang Diantar';

                    v_message :=
                        'Pesanan kamu sedang dalam proses pengiriman.';


                WHEN 'completed' THEN

                    v_title := 'Pesanan Selesai';

                    IF LOWER(COALESCE(NEW.fulfillment_method, '')) = 'pickup' THEN

                        v_message :=
                            'Pesanan kamu telah selesai diambil.';

                    ELSE

                        v_message :=
                            'Pesanan kamu telah selesai.';

                    END IF;


                WHEN 'cancelled' THEN

                    v_title := 'Pesanan Dibatalkan';

                    v_reason :=
                        NULLIF(
                            TRIM(COALESCE(NEW.cancellation_reason, '')),
                            ''
                        );

                    IF v_reason IS NOT NULL THEN

                        v_message :=
                            'Pesanan kamu dibatalkan. Alasan: ' || v_reason;

                    ELSE

                        v_message :=
                            'Pesanan kamu dibatalkan.';

                    END IF;


                ELSE

                    v_title := NULL;
                    v_message := NULL;

            END CASE;


            -- Insert notification if status is supported

            IF v_title IS NOT NULL AND v_message IS NOT NULL THEN

                INSERT INTO public.notifications (
                    user_id,
                    order_id,
                    title,
                    message,
                    event_key
                )
                VALUES (
                    NEW.buyer_id,
                    NEW.id,
                    v_title,
                    v_message,
                    v_event_key
                )
                ON CONFLICT (order_id, event_key) DO NOTHING;

            END IF;

        END IF;


        -- ====================================================
        -- HANDLE PAYMENT STATUS TRANSITION
        -- ====================================================

        IF LOWER(COALESCE(NEW.payment_status, '')) = 'paid'

           AND LOWER(COALESCE(OLD.payment_status, ''))
               IS DISTINCT FROM 'paid'

        THEN

            INSERT INTO public.notifications (
                user_id,
                order_id,
                title,
                message,
                event_key
            )
            VALUES (
                NEW.buyer_id,
                NEW.id,
                'Pembayaran Dikonfirmasi',
                'Pembayaran pesanan kamu telah dikonfirmasi.',
                'payment_status:paid'
            )
            ON CONFLICT (order_id, event_key) DO NOTHING;

        END IF;

    END IF;


    RETURN NEW;

END;
$$;


-- ============================================================
-- 7. SECURE TRIGGER FUNCTION
-- ============================================================

-- Ensure trusted database ownership

ALTER FUNCTION public.handle_order_status_notifications()
OWNER TO postgres;


-- Prevent direct execution by API roles

REVOKE EXECUTE
ON FUNCTION public.handle_order_status_notifications()
FROM PUBLIC, anon, authenticated;


-- ============================================================
-- 8. CREATE ORDERS TRIGGER
-- ============================================================

DROP TRIGGER IF EXISTS trg_orders_notifications
ON public.orders;


CREATE TRIGGER trg_orders_notifications

AFTER INSERT OR UPDATE

ON public.orders

FOR EACH ROW

EXECUTE FUNCTION public.handle_order_status_notifications();


-- ============================================================
-- 9. ENABLE SUPABASE REALTIME
-- ============================================================

DO $$

BEGIN

    ALTER PUBLICATION supabase_realtime
    ADD TABLE public.notifications;

EXCEPTION

    WHEN duplicate_object THEN
        NULL;

END $$;


-- ============================================================
-- 10. VERIFY NOTIFICATIONS TABLE
-- ============================================================

SELECT
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
AND table_name = 'notifications'
ORDER BY ordinal_position;


-- ============================================================
-- 11. VERIFY TRIGGER
-- ============================================================

SELECT
    trigger_name,
    event_manipulation,
    event_object_table,
    action_timing
FROM information_schema.triggers
WHERE trigger_schema = 'public'
AND event_object_table = 'orders'
AND trigger_name = 'trg_orders_notifications';


-- ============================================================
-- END OF MIGRATION
-- ============================================================
