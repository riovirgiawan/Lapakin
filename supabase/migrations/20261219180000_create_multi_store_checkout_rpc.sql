
-- T19: Atomic multi-store buyer checkout.

CREATE OR REPLACE FUNCTION public.create_multi_store_checkout(
    p_checkout_group_id UUID,
    p_buyer_id UUID,
    p_orders JSONB
)
RETURNS SETOF JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_user_id UUID;
    v_store JSONB;
    v_item JSONB;
    v_store_id UUID;
    v_product_id UUID;
    v_order_id UUID;

    v_fulfillment TEXT;
    v_payment TEXT;

    v_lat DOUBLE PRECISION;
    v_lng DOUBLE PRECISION;
    v_distance DOUBLE PRECISION;
    v_fee NUMERIC;
    v_base_fee NUMERIC;
    v_rate NUMERIC;

    v_subtotal NUMERIC;
    v_total NUMERIC;

    v_quantity INTEGER;
    v_item_count INTEGER;

    v_product_name TEXT;
    v_selling_price NUMERIC;
    v_cost_price NUMERIC;
    v_stock INTEGER;

    v_store_name TEXT;
    v_store_lat DOUBLE PRECISION;
    v_store_lng DOUBLE PRECISION;
    v_delivery_enabled BOOLEAN;
    v_store_active BOOLEAN;

    v_item_ids UUID[] := ARRAY[]::UUID[];
    v_store_ids UUID[] := ARRAY[]::UUID[];

BEGIN
    v_user_id := auth.uid();

    -- =====================================================
    -- 1. AUTHENTICATION AND BUYER OWNERSHIP
    -- =====================================================

    IF v_user_id IS NULL THEN
        RAISE EXCEPTION 'Authentication required';
    END IF;

    IF p_buyer_id IS DISTINCT FROM v_user_id THEN
        RAISE EXCEPTION
            'Buyer ID does not match authenticated user';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = v_user_id
          AND p.role = 'buyer'
    ) THEN
        RAISE EXCEPTION 'Only buyers can checkout';
    END IF;

    IF p_checkout_group_id IS NULL THEN
        RAISE EXCEPTION 'Checkout group ID is required';
    END IF;

    -- =====================================================
    -- 2. CHECKOUT IDEMPOTENCY LOCK
    -- Serialize concurrent requests using the same UUID.
    -- =====================================================

    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended(
            p_checkout_group_id::TEXT,
            0
        )
    );

    -- =====================================================
    -- 3. VALIDATE CHECKOUT JSON
    -- =====================================================

    IF jsonb_typeof(p_orders) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION
            'Checkout orders must be a JSON array';
    END IF;

    IF jsonb_array_length(p_orders) = 0 THEN
        RAISE EXCEPTION
            'Checkout must contain at least one store order';
    END IF;

    -- =====================================================
    -- 4. IDEMPOTENCY: RETURN EXISTING CHECKOUT
    -- =====================================================

    IF EXISTS (
        SELECT 1
        FROM public.checkout_groups cg
        WHERE cg.id = p_checkout_group_id
    ) THEN

        IF NOT EXISTS (
            SELECT 1
            FROM public.checkout_groups cg
            WHERE cg.id = p_checkout_group_id
              AND cg.buyer_id = v_user_id
        ) THEN
            RAISE EXCEPTION
                'Checkout group belongs to another buyer';
        END IF;

        IF NOT EXISTS (
            SELECT 1
            FROM public.orders o
            WHERE o.checkout_group_id = p_checkout_group_id
        ) THEN
            RAISE EXCEPTION
                'Checkout group exists without completed orders';
        END IF;

        RETURN QUERY
        SELECT jsonb_build_object(
            'id', o.id,
            'checkout_group_id', o.checkout_group_id,
            'buyer_id', o.buyer_id,
            'store_id', o.store_id,
            'store_name', s.store_name,
            'stores', jsonb_build_object(
                'store_name', s.store_name
            ),
            'fulfillment_method', o.fulfillment_method,
            'delivery_latitude', o.delivery_latitude,
            'delivery_longitude', o.delivery_longitude,
            'distance_km', o.distance_km,
            'delivery_fee', o.delivery_fee,
            'subtotal', o.subtotal,
            'total_amount', o.total_amount,
            'payment_method', o.payment_method,
            'payment_status', o.payment_status,
            'order_status', o.order_status,
            'stock_deducted', o.stock_deducted,
            'created_at', o.created_at,

            -- Return only buyer-safe order item fields.
            -- cost_price_snapshot is intentionally excluded.
            'order_items', (
                SELECT COALESCE(
                    jsonb_agg(
                        jsonb_build_object(
                            'id', oi.id,
                            'order_id', oi.order_id,
                            'product_id', oi.product_id,
                            'product_name_snapshot',
                                oi.product_name_snapshot,
                            'quantity', oi.quantity,
                            'selling_price_snapshot',
                                oi.selling_price_snapshot,
                            'subtotal', oi.subtotal
                        )
                    ),
                    '[]'::JSONB
                )
                FROM public.order_items oi
                WHERE oi.order_id = o.id
            )
        )
        FROM public.orders o
        JOIN public.stores s
            ON s.id = o.store_id
        WHERE o.checkout_group_id = p_checkout_group_id
        ORDER BY o.created_at;

        RETURN;
    END IF;

    -- =====================================================
    -- 5. CREATE CHECKOUT GROUP
    -- =====================================================

    INSERT INTO public.checkout_groups (
        id,
        buyer_id
    )
    VALUES (
        p_checkout_group_id,
        v_user_id
    );

    -- =====================================================
    -- 6. PROCESS EACH STORE ORDER
    -- =====================================================

    FOR v_store IN
        SELECT value
        FROM jsonb_array_elements(p_orders)
    LOOP

        v_store_id := (v_store->>'store_id')::UUID;

        IF v_store_id = ANY(v_store_ids) THEN
            RAISE EXCEPTION
                'Duplicate store in checkout';
        END IF;

        v_store_ids := array_append(
            v_store_ids,
            v_store_id
        );

        v_fulfillment := lower(
            COALESCE(v_store->>'fulfillment_method', '')
        );

        v_payment := lower(
            COALESCE(v_store->>'payment_method', '')
        );

        IF v_fulfillment NOT IN ('pickup', 'delivery') THEN
            RAISE EXCEPTION
                'Invalid fulfillment method';
        END IF;

        IF (v_fulfillment = 'pickup' AND v_payment <> 'cash')
           OR
           (v_fulfillment = 'delivery' AND v_payment <> 'cod') THEN
            RAISE EXCEPTION
                'Payment method does not match fulfillment method';
        END IF;

        -- =================================================
        -- 7. LOCK AND VALIDATE STORE
        -- =================================================

        SELECT
            s.store_name,
            s.latitude,
            s.longitude,
            s.delivery_enabled,
            s.is_active,
            s.base_delivery_fee,
            COALESCE(s.delivery_fee_per_km, 0)
        INTO
            v_store_name,
            v_store_lat,
            v_store_lng,
            v_delivery_enabled,
            v_store_active,
            v_base_fee,
            v_rate
        FROM public.stores s
        WHERE s.id = v_store_id
        FOR SHARE;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Store not found';
        END IF;

        -- Validate delivery fee configuration.
        IF v_base_fee < 0 OR v_rate < 0 THEN
            RAISE EXCEPTION
                'Store delivery fee configuration is invalid';
        END IF;

        IF v_store_active IS DISTINCT FROM TRUE THEN
            RAISE EXCEPTION
                'Store is inactive: %',
                v_store_name;
        END IF;

        -- Initialize delivery variables.
        v_lat := NULL;
        v_lng := NULL;
        v_distance := 0;
        v_fee := 0;

        -- =================================================
        -- 8. DELIVERY VALIDATION AND FEE CALCULATION
        -- =================================================

        IF v_fulfillment = 'delivery' THEN

            IF v_delivery_enabled IS DISTINCT FROM TRUE THEN
                RAISE EXCEPTION
                    'Delivery is disabled for store %',
                    v_store_name;
            END IF;

            IF v_store_lat IS NULL OR v_store_lng IS NULL THEN
                RAISE EXCEPTION
                    'Store location is incomplete';
            END IF;

            v_lat := (
                v_store->>'delivery_latitude'
            )::DOUBLE PRECISION;

            v_lng := (
                v_store->>'delivery_longitude'
            )::DOUBLE PRECISION;

            IF v_lat IS NULL OR v_lng IS NULL
               OR v_lat NOT BETWEEN -90 AND 90
               OR v_lng NOT BETWEEN -180 AND 180 THEN
                RAISE EXCEPTION
                    'Invalid delivery coordinates';
            END IF;

            -- Haversine distance in kilometers.
            v_distance := 6371.0 * 2 * asin(
                sqrt(
                    LEAST(
                        1.0,
                        GREATEST(
                            0.0,
                            power(
                                sin(
                                    radians(
                                        v_lat - v_store_lat
                                    ) / 2
                                ),
                                2
                            )
                            +
                            cos(radians(v_store_lat))
                            *
                            cos(radians(v_lat))
                            *
                            power(
                                sin(
                                    radians(
                                        v_lng - v_store_lng
                                    ) / 2
                                ),
                                2
                            )
                        )
                    )
                )
            );

            v_fee := round(
                v_base_fee + (v_distance * v_rate)
            );

        END IF;

        -- =================================================
        -- 9. VALIDATE STORE ORDER ITEMS
        -- =================================================

        IF jsonb_typeof(v_store->'items')
           IS DISTINCT FROM 'array' THEN
            RAISE EXCEPTION
                'Store order items must be a JSON array';
        END IF;

        IF jsonb_array_length(v_store->'items') = 0 THEN
            RAISE EXCEPTION
                'Store order must contain items';
        END IF;

        v_subtotal := 0;
        v_item_count := 0;
        v_item_ids := ARRAY[]::UUID[];

        -- =================================================
        -- 10. CREATE ORDER
        -- All operations roll back if any item fails.
        -- =================================================

        v_order_id := gen_random_uuid();

        INSERT INTO public.orders (
            id,
            checkout_group_id,
            buyer_id,
            store_id,
            fulfillment_method,
            delivery_latitude,
            delivery_longitude,
            distance_km,
            delivery_fee,
            subtotal,
            total_amount,
            payment_method,
            payment_status,
            order_status,
            stock_deducted
        )
        VALUES (
            v_order_id,
            p_checkout_group_id,
            v_user_id,
            v_store_id,
            v_fulfillment,
            v_lat,
            v_lng,
            round(v_distance::NUMERIC, 2),
            v_fee,
            0,
            v_fee,
            v_payment,
            'unpaid',
            'pending',
            FALSE
        );

        -- =================================================
        -- 11. PROCESS EACH PRODUCT
        -- =================================================

        FOR v_item IN
            SELECT value
            FROM jsonb_array_elements(v_store->'items')
        LOOP

            v_product_id := (
                v_item->>'product_id'
            )::UUID;

            v_quantity := (
                v_item->>'quantity'
            )::INTEGER;

            IF v_product_id IS NULL
               OR v_quantity IS NULL
               OR v_quantity <= 0 THEN
                RAISE EXCEPTION
                    'Invalid product ID or quantity';
            END IF;

            IF v_product_id = ANY(v_item_ids) THEN
                RAISE EXCEPTION
                    'Duplicate product in store order';
            END IF;

            v_item_ids := array_append(
                v_item_ids,
                v_product_id
            );

            -- Lock product and use authoritative database prices.
            SELECT
                p.product_name,
                p.selling_price,
                p.cost_price,
                p.stock
            INTO
                v_product_name,
                v_selling_price,
                v_cost_price,
                v_stock
            FROM public.products p
            WHERE p.id = v_product_id
              AND p.store_id = v_store_id
              AND p.is_active = TRUE
            FOR SHARE;

            IF NOT FOUND THEN
                RAISE EXCEPTION
                    'Product is unavailable or does not belong to store';
            END IF;

            IF v_stock < v_quantity THEN
                RAISE EXCEPTION
                    'Insufficient stock for product: %',
                    v_product_name;
            END IF;

            -- Create order item with price snapshots.
            INSERT INTO public.order_items (
                order_id,
                product_id,
                product_name_snapshot,
                quantity,
                selling_price_snapshot,
                cost_price_snapshot,
                subtotal
            )
            VALUES (
                v_order_id,
                v_product_id,
                v_product_name,
                v_quantity,
                v_selling_price,
                v_cost_price,
                v_quantity * v_selling_price
            );

            v_subtotal := v_subtotal
                + (v_quantity * v_selling_price);

            v_item_count := v_item_count + 1;

        END LOOP;

        IF v_item_count = 0 THEN
            RAISE EXCEPTION
                'Store order contains no valid items';
        END IF;

        -- =================================================
        -- 12. UPDATE ORDER TOTAL
        -- =================================================

        v_total := v_subtotal + v_fee;

        UPDATE public.orders
        SET
            subtotal = v_subtotal,
            total_amount = v_total,
            updated_at = NOW()
        WHERE id = v_order_id;

    END LOOP;

    -- =====================================================
    -- 13. RETURN CREATED ORDERS
    -- Buyer-safe fields only; HPP is excluded.
    -- =====================================================

    RETURN QUERY
    SELECT jsonb_build_object(
        'id', o.id,
        'checkout_group_id', o.checkout_group_id,
        'buyer_id', o.buyer_id,
        'store_id', o.store_id,
        'store_name', s.store_name,
        'stores', jsonb_build_object(
            'store_name', s.store_name
        ),
        'fulfillment_method', o.fulfillment_method,
        'delivery_latitude', o.delivery_latitude,
        'delivery_longitude', o.delivery_longitude,
        'distance_km', o.distance_km,
        'delivery_fee', o.delivery_fee,
        'subtotal', o.subtotal,
        'total_amount', o.total_amount,
        'payment_method', o.payment_method,
        'payment_status', o.payment_status,
        'order_status', o.order_status,
        'stock_deducted', o.stock_deducted,
        'created_at', o.created_at,

        'order_items', (
            SELECT COALESCE(
                jsonb_agg(
                    jsonb_build_object(
                        'id', oi.id,
                        'order_id', oi.order_id,
                        'product_id', oi.product_id,
                        'product_name_snapshot',
                            oi.product_name_snapshot,
                        'quantity', oi.quantity,
                        'selling_price_snapshot',
                            oi.selling_price_snapshot,
                        'subtotal', oi.subtotal
                    )
                ),
                '[]'::JSONB
            )
            FROM public.order_items oi
            WHERE oi.order_id = o.id
        )
    )
    FROM public.orders o
    JOIN public.stores s
        ON s.id = o.store_id
    WHERE o.checkout_group_id = p_checkout_group_id
    ORDER BY o.created_at;

END;
$$;


-- =========================================================
-- 14. RPC PERMISSIONS
-- =========================================================

REVOKE ALL ON FUNCTION public.create_multi_store_checkout(
    UUID,
    UUID,
    JSONB
)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.create_multi_store_checkout(
    UUID,
    UUID,
    JSONB
)
TO authenticated;

