CREATE PROCEDURE wms.p_mvt_calculate_inner(IN vi_mov bigint)
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_count1   INTEGER := 0;
  x_count2   INTEGER := 0;

  x_sum1     DECIMAL(19, 4) := 0;
  x_sum2     DECIMAL(19, 4) := 0;

BEGIN

/* =================================================================================================================================================== */

IF NOT EXISTS(SELECT * FROM wms.mvt WHERE id_mov = vi_mov) THEN
  RETURN;
END IF;

SELECT  COUNT(*), SUM(b.qty_item * a.unit_price) INTO x_count1, x_sum1
FROM wms.w_item a INNER JOIN (select * from wms.mvtx where id_mov = vi_mov) b ON a.id_item = b.id_item;

SELECT  COUNT(*), SUM(b.qty_item * a.unit_price) INTO x_count2, x_sum2
FROM wms.w_item a INNER JOIN (select * from wms.mvtx where id_mov = vi_mov) b ON a.id_item = b.id_item
WHERE b.flag_action > 0;

UPDATE wms.mv_main
SET
  items_total = x_count1,
  items_moved = x_count2,
  cost_total  = COALESCE(x_sum1, 0),
  cost_moved  = COALESCE(x_sum2, 0)
WHERE id_mov = vi_mov;

/* =================================================================================================================================================== */

END;
$$;