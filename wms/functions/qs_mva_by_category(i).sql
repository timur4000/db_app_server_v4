CREATE FUNCTION wms.qs_mva_by_category(v_id_cat integer) RETURNS TABLE(id_mov bigint)
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF v_id_cat <= 0 THEN

    RETURN QUERY SELECT DISTINCT a.id_mov FROM wms.mva a ORDER BY a.id_mov;

  RETURN; END IF;

  RETURN QUERY  ---- Список всех поступлений, в которых имеются товары указанной категории ----
     
      SELECT DISTINCT a.id_mov as "id_mov" FROM wms.w_item a 

        INNER JOIN wms.w_nomen b ON a.id_nomen = b.id_nomen

        INNER JOIN xc.v_wms_cat_s2 f ON b.id_cat = f.id_object

        WHERE xm.f_where_parent_object( f.line_parent, v_id_cat, b.id_cat );
 
  RETURN;
 END
$$;