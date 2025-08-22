CREATE FUNCTION xm.rs_lang(v_include_unknown_lang boolean DEFAULT false) RETURNS SETOF xm.a_lang
    LANGUAGE plpgsql
    AS $$

BEGIN

  IF (xn.bool_sys_ml_enabled()) THEN
  RETURN QUERY
    SELECT * FROM xm.a_lang WHERE (v_include_unknown_lang = FALSE AND id_object > 0) OR (v_include_unknown_lang)  order BY id_object;
  ELSE 
  RETURN QUERY
    SELECT * FROM xm.a_lang WHERE id_object = xn.int4_sys_ml_default_language();
  END IF;

END; $$;