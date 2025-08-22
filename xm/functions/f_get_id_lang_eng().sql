CREATE FUNCTION xm.f_get_id_lang_eng() RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE x_id_lang_english INTEGER := 0;
BEGIN
  SELECT id_object INTO x_id_lang_english FROM xm.a_lang WHERE f_code = 'eng';
  RETURN COALESCE(x_id_lang_english, 0);
END;
$$;