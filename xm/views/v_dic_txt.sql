CREATE VIEW xm.v_dic_txt AS
 SELECT a1.id_msg AS "IdMsg",
    a1.f_code AS "CodeMsg",
    max(
        CASE
            WHEN (b1.f_code = 'eng'::text) THEN a2.f_msg
            ELSE NULL::text
        END) AS "Eng",
    max(
        CASE
            WHEN (b1.f_code = 'rus'::text) THEN a2.f_msg
            ELSE NULL::text
        END) AS "Rus",
    max(
        CASE
            WHEN (b1.f_code = 'tuk'::text) THEN a2.f_msg
            ELSE NULL::text
        END) AS "Tuk"
   FROM ((xm.a_dic a1
     LEFT JOIN xm.a_dic_txt a2 ON ((a1.id_msg = a2.id_msg)))
     LEFT JOIN xm.a_lang b1 ON ((a2.id_lang = b1.id_object)))
  GROUP BY a1.id_msg, a1.f_code
  ORDER BY a1.id_msg;