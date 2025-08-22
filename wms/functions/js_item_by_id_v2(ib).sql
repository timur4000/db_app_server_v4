CREATE FUNCTION wms.js_item_by_id_v2(v_id_lang integer, v_id_item bigint) RETURNS text
    LANGUAGE plpgsql
    AS $$
  DECLARE v_result TEXT;
BEGIN   

  v_result  := json_agg(query1) FROM ( SELECT * FROM wms.rs_item_v2(i_lang, v_id_item) ) query1;
  v_result  := COALESCE(v_result, '[]');
  RETURN v_result;

END
$$;