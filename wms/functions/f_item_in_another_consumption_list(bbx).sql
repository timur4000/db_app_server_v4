CREATE FUNCTION wms.f_item_in_another_consumption_list(v_id_item bigint, v_id_mov bigint, v_date_mov timestamp without time zone DEFAULT NULL::timestamp without time zone) RETURNS bigint
    LANGUAGE plpgsql
    AS $$

DECLARE 

 /* 
 
  Функция вернёт значение ID_MOV другого расходования (более позднего по времени) этого же предмета.
  Если функция вернула число ноль, то это значит что более позднего по времени расходования не существует.
 
 */

 x_id_mov BIGINT := 0;
 x_date   wms.mv_main.d_mov%TYPE;

BEGIN
  
  v_id_item := COALESCE(v_id_item, 0);   ---- Предмет      ----
  v_id_mov  := COALESCE(v_id_mov,  0);   ---- Перемещение  ----
  
  IF v_id_item = 0 OR v_id_mov = 0 THEN
     RETURN x_id_mov;
  END IF;


  IF v_date_mov IS NULL THEN
     Select d_mov INTO v_date_mov FROM wms.mv_main WHERE id_mov = v_id_mov;
  END IF;


  ---- Правило - расходование выполняется не ранее чем через 1 секунд после предыдущего трансфера ----
  v_date_mov := v_date_mov - INTERVAL '1 seconds';


  select x1.id_mov INTO   x_id_mov
  
  from wms.mvcx x2 
  
  inner join wms.mv_main x1 
  
  on x2.id_mov = x1.id_mov 
  
  where x2.id_item = v_id_item and x1.d_mov > v_date_mov AND x1.id_mov != v_id_mov;
  

  RETURN COALESCE(x_id_mov, 0);

END;
$$;