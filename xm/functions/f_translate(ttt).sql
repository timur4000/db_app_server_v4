CREATE FUNCTION xm.f_translate(v_lang text, v_code text, v_eng_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$

  DECLARE i_lang INTEGER;

BEGIN

  i_lang := xm.f_get_id_lang(v_lang);

  RETURN  xm.f_translate(i_lang, v_code, v_eng_text) ;

END;

$$;