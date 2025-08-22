CREATE VIEW xm.v_dic_eng AS
 SELECT a1.id_msg AS "IdMsg",
    a1.f_code AS "CodeMsg",
    a2.f_msg AS "TextEng"
   FROM (xm.a_dic a1
     LEFT JOIN ( SELECT a_dic_txt.id_msg,
            a_dic_txt.id_lang,
            a_dic_txt.f_msg
           FROM xm.a_dic_txt
          WHERE (a_dic_txt.id_lang = cn.id_lang_eng())) a2 ON ((a1.id_msg = a2.id_msg)))
  ORDER BY a1.id_msg;