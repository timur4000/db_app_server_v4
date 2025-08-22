CREATE FUNCTION xm.f_translate(i_lang integer, v_code text, v_eng_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
  DECLARE x_result TEXT := ''::TEXT; x_empty TEXT := ''::TEXT; x_id_msg INTEGER; x_id_lang_eng INTEGER;

BEGIN

 v_code := fx.not_null(v_code); v_eng_text := fx.not_null(v_eng_text);
 
 IF v_code = x_empty AND v_eng_text = x_empty THEN
   RETURN x_result;
 END IF;
 

 IF v_code != x_empty THEN

     SELECT a2.f_msg INTO x_result FROM
      (select id_msg from xm.a_dic where f_code ilike v_code order by f_code limit 1) a1
     LEFT JOIN
      (select id_msg, f_msg from xm.a_dic_txt where id_lang = i_lang) a2
     ON a1.id_msg = a2.id_msg;

     x_result := fx.not_null(x_result);

 END IF;

 IF x_result != x_empty THEN
   RETURN x_result;
 END IF;

 IF v_eng_text != x_empty THEN

   select id_object into x_id_lang_eng from xm.a_lang where f_code = cx.lang_english();

   SELECT id_msg INTO x_id_msg FROM xm.a_dic_txt WHERE id_lang = x_id_lang_eng AND f_msg ilike v_eng_text LIMIT 1;

   SELECT f_msg  INTO x_result FROM xm.a_dic_txt WHERE id_msg = x_id_msg AND id_lang = i_lang;

   x_result := fx.not_null(x_result);

 END IF;

 RETURN x_result;

END;

$$;