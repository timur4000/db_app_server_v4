CREATE FUNCTION wms.js_mvc_by_id(v_id_lang integer, v_id_mov bigint) RETURNS text
    LANGUAGE plpgsql
    AS $$
  DECLARE v_result TEXT;
BEGIN   

  v_result  := json_agg(query1) FROM ( SELECT * FROM wms.rs_mvc_v1(v_id_lang, v_id_mov)  /* WHERE "IdMov" = v_id_mov */ ) query1;
  RETURN fx.check_collection_is_not_null(v_result);

END
$$;