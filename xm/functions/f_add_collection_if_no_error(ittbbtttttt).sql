CREATE FUNCTION xm.f_add_collection_if_no_error(v_error integer, v_rc text, v_collection text, v_id_row bigint DEFAULT 0, v_id_group bigint DEFAULT 0, v_code text DEFAULT ''::text, v_type text DEFAULT ''::text, v_name text DEFAULT ''::text, v_msg text DEFAULT ''::text, v_note text DEFAULT ''::text, v_comment text DEFAULT ''::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF v_error != 0 THEN
     RETURN v_rc;
  END IF; 

  RETURN xm.f_return_code_add(v_rc, v_collection, v_id_row, v_id_group, v_error, v_code, v_type, v_name, v_msg, v_note, v_comment); 

END 
$$;