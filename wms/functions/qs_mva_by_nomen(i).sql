CREATE FUNCTION wms.qs_mva_by_nomen(v_id_nomen integer) RETURNS TABLE(id_mov bigint)
    LANGUAGE plpgsql
    AS $$
BEGIN   ---- Список всех поступлений, в которых имеются товары указанной номенклатуры ----

  IF v_id_nomen <= 0 THEN
    RETURN QUERY SELECT DISTINCT a.id_mov FROM wms.mva a ORDER BY a.id_mov;
  RETURN; END IF;

  RETURN QUERY SELECT DISTINCT a.id_mov FROM wms.w_item a WHERE id_nomen = v_id_nomen ORDER BY a.id_mov;
    
      /*
      IF NOT FOUND THEN

          RETURN QUERY 
          
            SELECT id_mov FROM 
            ( 
              SELECT DISTINCT id_mov 
                FROM wms.mva 
              UNION 
              SELECT -1 FROM xm.a_status WHERE id_object = 0
            ) query1
            ORDER BY query1.id_mov;

      END IF;
      */  
 END
$$;