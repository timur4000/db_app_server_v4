CREATE FUNCTION wms.f_item_availability_time(v_id_item bigint) RETURNS timestamp without time zone
    LANGUAGE plpgsql
    AS $$
  
  DECLARE 
  
  v_result  TIMESTAMP(0);
  v_d1      TIMESTAMP(0);
  v_d2      TIMESTAMP(0);
   
BEGIN   

  /*
  
  У каждого предмета есть своя точка времени, 
  начиная с которой предмет становится доступным 
  для проведения таких операций как
  ПЕРЕМЕЩЕНИЕ или РАСХОДОВАНИЕ.

  Эту точку времени необходимо проверять для поддержания  
  логической целостности, в частности хронологии событий.
  
  Самая первая такая точка - это дата поступления предмета.
  Затем следует найти дату самого последнего перемещения или расходования.
 
  */

  SELECT 
  
        MAX(x2.d_mov) INTO v_result 
  
  from 
  
  (SELECT id_mov FROM wms.v_item_real where id_item = v_id_item) x1 
  
  inner join wms.mv_main x2 
  
        ON x1.id_mov = x2.id_mov;


  IF v_result IS NULL THEN
     RETURN NULL; ---- Такого предмета нет, либо он ещё не поступил на склад, либо уже весь израсходован ----
  END IF;


  select MAX(x2.d_mov) into v_d1 
  from 
  (select id_mov from wms.mvtx where id_item = v_id_item) x1 inner join wms.mv_main x2 on x1.id_mov = x2.id_mov;


  select MAX(x2.d_mov) into v_d2 
  from 
  (select id_mov from wms.mvcx where id_item = v_id_item) x1 inner join wms.mv_main x2 on x1.id_mov = x2.id_mov;


  v_d1 := COALESCE( v_d1, v_result ); ---- Дата самого позднего перемещения  ----
  
  v_d2 := COALESCE( v_d2, v_result ); ---- Дата самого позднего расходования ----
  
  v_result = GREATEST( v_d1, v_d2, v_result );


  IF (v_result IS NOT NULL) THEN
      v_result := v_result + INTERVAL '1 second'; ---- Действие может быть произведено не ранее, чем через 1 секунду после завершения предыдущего действия ----
  END IF;


  RETURN v_result;
  
END
$$;