CREATE FUNCTION fx.throw_exc(v_msg text DEFAULT NULL::text, v_note text DEFAULT ''::text, v_com text DEFAULT ''::text, v_pak text DEFAULT ''::text, v_return_code text DEFAULT ''::text, v_info text DEFAULT ''::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

    v_msg := TRIM(v_msg);
    if (v_msg = ''::TEXT) THEN v_msg := NULL; END IF;
    v_msg := COALESCE(v_msg, 'An error has occurred');
  
    RAISE EXCEPTION '%', v_msg 
    USING 
      HINT   = COALESCE(v_com,  ''::TEXT),
      DETAIL = COALESCE(v_note, ''::TEXT),
      TABLE  = COALESCE(v_pak,  ''::TEXT),
      schema = COALESCE(v_info, ''::TEXT),
      column = COALESCE(v_return_code, ''::TEXT);

   RETURN v_msg;

END;
$$;