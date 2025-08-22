CREATE FUNCTION xm.f_translate(v_lang text, v_code_or_eng_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

 RETURN xm.f_translate(v_lang, v_code_or_eng_text, v_code_or_eng_text);

END;

$$;