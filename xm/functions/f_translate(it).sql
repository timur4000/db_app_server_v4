CREATE FUNCTION xm.f_translate(i_lang integer, v_code_or_eng_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

 RETURN xm.f_translate(i_lang, v_code_or_eng_text, v_code_or_eng_text);

END;

$$;