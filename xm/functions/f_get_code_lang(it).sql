CREATE FUNCTION xm.f_get_code_lang(v_id_lang integer, v_code_lang text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
  v_result TEXT := ''::TEXT;
BEGIN

IF xn.bool_sys_ml_enabled() = FALSE THEN
   RETURN xn.text_sys_ml_default_language();
END IF;


v_id_lang   := COALESCE(v_id_lang,          0);
v_code_lang := TRIM(COALESCE(v_code_lang, ''::TEXT));

SELECT 
f_code 
INTO v_result 
FROM xm.a_lang 
WHERE 
(id_object = v_id_lang AND v_id_lang > 0 AND v_code_lang = ''::TEXT)
OR
(f_code = v_code_lang  AND v_code_lang != ''::TEXT);

RETURN COALESCE(v_result, xn.text_sys_ml_default_language());

END;
$$;