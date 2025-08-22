CREATE FUNCTION wms.qs_mvc_by_category(v_id_cat integer) RETURNS TABLE(id_mov bigint)
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF v_id_cat <= 0 THEN

    RETURN QUERY SELECT DISTINCT a.id_mov FROM wms.mvc a ORDER BY a.id_mov;

  RETURN; END IF;

  RETURN QUERY  ---- Список всех расходований, в которых имеются товары указанной категории ----
     
      SELECT DISTINCT a.id_mov FROM wms.mvcx a 

        INNER JOIN wms.w_item  h ON a.id_item = h.id_item

        INNER JOIN wms.w_nomen b ON h.id_nomen = b.id_nomen

        INNER JOIN xc.v_wms_cat_s2 f ON b.id_cat = f.id_object

        WHERE xm.f_where_parent_object( f.line_parent, v_id_cat, b.id_cat );
 
  RETURN;
 END
$$;