CREATE PROCEDURE wms.p_mva_calculate_inner(IN vi_mov bigint)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_count1   INTEGER := 0; ---- Число товаров всего                ----
 x_count2   INTEGER := 0; ---- Число товаров поступивших на склад ----

 x_sum1     DECIMAL(19, 4) := 0; ---- Стоимость товаров всего                ----
 x_sum2     DECIMAL(19, 4) := 0; ---- Стоимость товаров поступивших на склад ----

BEGIN

vi_mov  := fn.not_null(vi_mov);

IF NOT EXISTS(SELECT * FROM wms.mva WHERE id_mov = vi_mov) THEN
  RETURN;
END IF;

SELECT  COUNT(*), SUM(qty_start * unit_price) INTO x_count1, x_sum1
FROM wms.w_item
WHERE id_mov = vi_mov;

SELECT  COUNT(*), SUM(qty_start * unit_price) INTO x_count2, x_sum2
FROM wms.w_item
WHERE id_mov = vi_mov AND flag_arrival > 0;

UPDATE wms.mv_main

SET

  items_total = COALESCE(x_count1, 0),
  items_moved = COALESCE(x_count2, 0),

  cost_total  = COALESCE(x_sum1, 0),
  cost_moved  = COALESCE(x_sum2, 0)

WHERE id_mov = vi_mov;

END;
$$;