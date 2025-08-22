CREATE FUNCTION xm.rs_dic(v_id_lang integer, v_code_lang text) RETURNS TABLE("IdMsg" bigint, "CodeMsg" text, "TextEng" text, "TextMsg" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

 x_id_lang_user  INTEGER := xm.f_get_id_lang   (v_id_lang, v_code_lang);

BEGIN

RETURN QUERY
 
SELECT

  1000000 + a1.id_msg AS "IdMsg",
  a1.f_code AS "CodeMsg",
  a2.f_msg  AS "TextEng",

  CASE WHEN x_id_lang_user = cn.id_lang_eng() THEN ''::TEXT ELSE a3.f_msg END  AS "TextMsg"

FROM xm.a_dic a1

  LEFT JOIN (SELECT * FROM xm.a_dic_txt where id_lang = cn.id_lang_eng()) a2  ON a1.id_msg = a2.id_msg

  LEFT JOIN (SELECT * FROM xm.a_dic_txt where id_lang = x_id_lang_user)   a3   ON a1.id_msg = a3.id_msg

UNION

SELECT

  a1.id_msg as "IdMsg",

  a1.f_code as "CodeMsg",

  a2.f_msg  as "TextEng",

  a3.f_msg  as "TextMsg"

FROM xm.a_message a1

       LEFT JOIN (SELECT * FROM xm.a_message_txt where id_lang = cn.id_lang_eng()) a2 ON a1.id_msg = a2.id_msg

       LEFT JOIN (SELECT * FROM xm.a_message_txt where id_lang = x_id_lang_user  ) a3 ON a1.id_msg = a3.id_msg

 WHERE a1.id_msg > 0

 ORDER BY 1, 2, 3;

END; $$;