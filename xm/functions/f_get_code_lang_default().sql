CREATE FUNCTION xm.f_get_code_lang_default() RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE x_lang_default TEXT := ''::TEXT;
BEGIN
  SELECT f_code INTO x_lang_default FROM xm.a_lang WHERE id_object = xm.f_get_id_lang_default ();
  RETURN COALESCE(x_lang_default, ''::TEXT);
END;
$$;