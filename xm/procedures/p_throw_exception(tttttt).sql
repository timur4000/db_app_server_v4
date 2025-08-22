CREATE PROCEDURE xm.p_throw_exception(IN v_msg text DEFAULT NULL::text, IN v_detail text DEFAULT NULL::text, IN v_hint text DEFAULT NULL::text, IN v_schema text DEFAULT NULL::text, IN v_table text DEFAULT NULL::text, IN v_column text DEFAULT NULL::text)
    LANGUAGE plpgsql
    AS $$
BEGIN

  v_msg := TRIM(v_msg);
  if (v_msg = ''::TEXT) THEN v_msg := NULL; END IF;
  v_msg := COALESCE(v_msg, 'An error has occurred');

  RAISE EXCEPTION '%', v_msg
    USING
      HINT   = COALESCE(v_hint,     ''::TEXT),
      DETAIL = COALESCE(v_detail,   ''::TEXT),
      TABLE  = COALESCE(v_table,    ''::TEXT),
      schema = COALESCE(v_schema,   ''::TEXT),
      column = COALESCE(v_column,   ''::TEXT);

END; $$;