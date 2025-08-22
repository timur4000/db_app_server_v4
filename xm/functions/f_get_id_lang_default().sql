CREATE FUNCTION xm.f_get_id_lang_default() RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE x_id_lang_default INTEGER := 0;
BEGIN
  SELECT id_object INTO x_id_lang_default FROM xm.a_lang WHERE f_code = xn.text_sys_ml_default_language();
  RETURN COALESCE(x_id_lang_default, 0);
END;
$$;