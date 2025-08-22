CREATE VIEW xm.v_person_names_v1 AS
 SELECT a1.id_person,
    ( SELECT jsonb_object_agg(a3.f_code, jsonb_build_object('Sn', a2.person_sn, 'Fn', a2.person_fn, 'Pn', a2.person_pn)) AS jsonb_object_agg
           FROM (xm.h_person_txt a2
             JOIN xm.a_lang a3 ON ((a2.id_lang = a3.id_object)))
          WHERE (a2.id_person = a1.id_person)) AS person_names
   FROM xm.h_person a1
  ORDER BY a1.id_person;