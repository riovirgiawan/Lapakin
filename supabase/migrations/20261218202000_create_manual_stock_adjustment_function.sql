
CREATE OR REPLACE FUNCTION public.adjust_product_stock(
    p_product_id UUID,
    p_movement_type TEXT,
    p_quantity_change INTEGER,
    p_note TEXT DEFAULT NULL
)
RETURNS TABLE (
    previous_stock INTEGER,
    current_stock INTEGER,
    min_stock INTEGER,
    product_name TEXT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_previous_stock INTEGER;
    v_new_stock INTEGER;
    v_min_stock INTEGER;
    v_product_name TEXT;
BEGIN
    IF auth.uid() IS NULL THEN
        RAISE EXCEPTION 'Pengguna belum login.';
    END IF;

    IF p_product_id IS NULL THEN
        RAISE EXCEPTION 'ID produk tidak boleh kosong.';
    END IF;

    IF p_movement_type IS NULL
        OR p_movement_type NOT IN ('IN', 'OUT', 'ADJUSTMENT') THEN
        RAISE EXCEPTION 'Jenis perubahan stok tidak valid.';
    END IF;

    IF p_quantity_change IS NULL OR p_quantity_change = 0 THEN
        RAISE EXCEPTION 'Perubahan stok tidak boleh nol.';
    END IF;

    IF p_movement_type = 'IN' AND p_quantity_change < 0 THEN
        RAISE EXCEPTION 'Stok masuk harus bernilai positif.';
    END IF;

    IF p_movement_type = 'OUT' AND p_quantity_change > 0 THEN
        RAISE EXCEPTION 'Stok keluar harus bernilai negatif.';
    END IF;

    SELECT
        p.stock,
        p.minimum_stock,
        p.product_name
    INTO
        v_previous_stock,
        v_min_stock,
        v_product_name
    FROM public.products AS p
    INNER JOIN public.stores AS s
        ON s.id = p.store_id
    INNER JOIN public.profiles AS pr
        ON pr.id = auth.uid()
    WHERE p.id = p_product_id
        AND s.owner_id = auth.uid()
        AND pr.role = 'seller'
    FOR UPDATE OF p;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Produk tidak ditemukan atau bukan milik Seller.';
    END IF;

    v_new_stock := v_previous_stock + p_quantity_change;

    IF v_new_stock < 0 THEN
        RAISE EXCEPTION 'Stok tidak mencukupi. Stok tersedia: %',
            v_previous_stock;
    END IF;

    UPDATE public.products AS p
    SET stock = v_new_stock
    WHERE p.id = p_product_id;

    INSERT INTO public.stock_movements (
        product_id,
        actor_id,
        movement_type,
        quantity_change,
        note
    )
    VALUES (
        p_product_id,
        auth.uid(),
        p_movement_type,
        p_quantity_change,
        NULLIF(TRIM(p_note), '')
    );

    RETURN QUERY
    SELECT
        v_previous_stock,
        v_new_stock,
        v_min_stock,
        v_product_name;
END;
$$;

REVOKE ALL ON FUNCTION public.adjust_product_stock(
    UUID,
    TEXT,
    INTEGER,
    TEXT
) FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.adjust_product_stock(
    UUID,
    TEXT,
    INTEGER,
    TEXT
) TO authenticated;
