CREATE VIEW xm.v_dic_main AS
 SELECT a1.id_msg AS "IdMsg",
    a1.f_code AS "CodeMsg",
    a2.f_msg AS "Eng"
   FROM ((xm.a_dic a1
     LEFT JOIN xm.a_dic_txt a2 ON ((a1.id_msg = a2.id_msg)))
     LEFT JOIN xm.a_lang b1 ON ((a2.id_lang = b1.id_object)))
  WHERE (b1.f_code = 'eng'::text)
  ORDER BY a1.id_msg;