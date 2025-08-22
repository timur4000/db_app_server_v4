CREATE VIEW xm.v_person_full_name_v1 AS
 SELECT a1.id_person,
    ( SELECT jsonb_object_agg(a3.f_code, ((a2.person_sn || ' '::text) || a2.person_fn)) AS jsonb_object_agg
           FROM (xm.h_person_txt a2
             JOIN xm.a_lang a3 ON ((a2.id_lang = a3.id_object)))
          WHERE (a2.id_person = a1.id_person)) AS full_name
   FROM xm.h_person a1
  ORDER BY a1.id_person;