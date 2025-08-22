CREATE FUNCTION wms.js_mvax(v_id_lang integer, v_id_mov bigint) RETURNS text
    LANGUAGE plpgsql
    AS $$
  DECLARE v_result TEXT;
BEGIN   

  v_result := json_agg(query1) FROM ( SELECT * FROM wms.v_item_v1 WHERE "IdMov" = v_id_mov) query1;
  v_result  := COALESCE(v_result, '[]');
  RETURN v_result;
  
END
$$;