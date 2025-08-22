CREATE FUNCTION xm.f_auto_add_text(i_lang integer, v_lang text, v_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$ 
DECLARE 
 x_result TEXT := ''::TEXT; x_lang TEXT; 
BEGIN 

 IF (xn.bool_sys_ml_enabled() = FALSE) THEN
    RETURN x_result;
 END IF;

 v_lang := fx.not_null(v_lang);

 IF i_lang < 1 AND v_lang = ''::TEXT THEN
    RETURN x_result;
 END IF;

 x_result := xn.text_sys_ml_auto_add_text();

 x_result := REPLACE(x_result, ' '::TEXT, ''::TEXT);

 IF x_result = ''::TEXT THEN
    RETURN x_result;
 END IF;

 v_text := fx.not_null(v_text);

 if (v_text = ''::TEXT) THEN
    RETURN x_result;
 END IF;



 x_result := ',' || x_result || ',';

 v_lang := xm.f_get_code_lang(i_lang, v_lang);

 x_lang := '%,' || v_lang || ',%';

 IF (x_result ILIKE x_lang) THEN

     x_result := TRIM( COALESCE(v_text, ''::TEXT) );

     IF (x_result != ''::TEXT) THEN
        x_result := '(' || v_lang || ') ' || x_result;
     END IF;

 ELSE

     x_result := ''::TEXT;
    
 END IF;

 RETURN x_result;

END; $$;