CREATE FUNCTION wms.qs_mv_item_history(v_id_item bigint) RETURNS TABLE(id_mov bigint, id_type integer, id_user integer, d_mov timestamp without time zone, id_item bigint, flag_action integer)
    LANGUAGE plpgsql
    AS $$

---- DECLARE  x_time TIMESTAMP := CURRENT_TIMESTAMP;

BEGIN

  RETURN QUERY  ---- Функция выдаёт список - история всех движений по данному предмету. Можно использовать для защиты хронологической логики ----

  SELECT 
  
  a.id_mov, a.id_type, a.id_user, a.d_mov, b.id_item, b.flag_action 
  
  FROM wms.mv_main a

  INNER JOIN

  (
    SELECT x1.id_mov, x1.id_item, 1 as "flag_action" FROM wms.w_item x1 WHERE x1.id_item = v_id_item AND x1.flag_arrival > 0
    UNION
    SELECT x2.id_mov, x2.id_item, x2.flag_action     FROM wms.mvtx   x2 WHERE x2.id_item = v_id_item
    UNION
    SELECT x3.id_mov, x3.id_item, x3.flag_action     FROM wms.mvcx   x3 WHERE x3.id_item = v_id_item
  ) b

  ON a.id_mov = b.id_mov

  ORDER BY a.d_mov, a.id_mov;
  
END;
$$;