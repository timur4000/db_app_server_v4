CREATE FUNCTION wms.qs_mvt_by_nomen(v_id_nomen integer) RETURNS TABLE(id_mov bigint)
    LANGUAGE plpgsql
    AS $$
BEGIN   ---- Список всех перемещений, в которых имеются товары указанной номенклатуры ----

  IF v_id_nomen <= 0 THEN
    RETURN QUERY SELECT DISTINCT a.id_mov FROM wms.mvt a ORDER BY a.id_mov;
  RETURN; END IF;



  RETURN QUERY 
  
      SELECT DISTINCT b.id_mov 
      
      FROM (select id_item FROM wms.w_item WHERE id_nomen = v_id_nomen order by id_item)  a 
    
      INNER JOIN wms.mvtx b on a.id_item = b.id_item
      
      ORDER BY b.id_mov;
    
 END
$$;