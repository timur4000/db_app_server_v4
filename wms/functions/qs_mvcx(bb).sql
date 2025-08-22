CREATE FUNCTION wms.qs_mvcx(v_id_mov bigint, v_id_item bigint DEFAULT 0) RETURNS SETOF wms.w_item
    LANGUAGE plpgsql
    AS $$
BEGIN   
  RETURN QUERY 
    SELECT * FROM wms.w_item a
      INNER JOIN ( SELECT id_item FROM wms.mvcx WHERE id_mov = v_id_mov AND (v_id_item = 0 OR id_item = v_id_item) ) b
        ON a.id_item = b.id_item
          ORDER BY a.id_nomen, a.id_item;
END
$$;