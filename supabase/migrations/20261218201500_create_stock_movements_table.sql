
CREATE TABLE public.stock_movements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID NOT NULL
        REFERENCES public.products(id) ON DELETE RESTRICT,
    order_id UUID,
    actor_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE RESTRICT,
    movement_type TEXT NOT NULL CHECK (
        movement_type IN ('IN', 'OUT', 'RETURN', 'ADJUSTMENT')
    ),
    quantity_change INTEGER NOT NULL CHECK (
        quantity_change <> 0
    ),
    note TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT stock_movements_quantity_direction CHECK (
        (movement_type IN ('IN', 'RETURN') AND quantity_change > 0)
        OR (movement_type = 'OUT' AND quantity_change < 0)
        OR movement_type = 'ADJUSTMENT'
    )
);

CREATE INDEX stock_movements_product_created_at_idx
ON public.stock_movements (product_id, created_at DESC);

CREATE INDEX stock_movements_order_id_idx
ON public.stock_movements (order_id);

ALTER TABLE public.stock_movements ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.stock_movements
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE public.stock_movements
TO authenticated;

CREATE POLICY "Sellers can view own stock movements"
ON public.stock_movements
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.products AS p
        JOIN public.stores AS s
            ON s.id = p.store_id
        WHERE p.id = stock_movements.product_id
        AND s.owner_id = auth.uid()
    )
    AND EXISTS (
        SELECT 1
        FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role = 'seller'
    )
);
