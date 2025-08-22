CREATE VIEW xm.v_person_names_for_event_log_v1 AS
 SELECT a1.id_lang,
    a1.id_person,
    a2.id_person_event,
    a1.id_resp,
    a3.id_person_event AS id_resp_event,
    COALESCE(((((t2.person_sn || ' '::text) || t2.person_fn) || ' '::text) || t2.person_pn), ''::text) AS person_name,
    COALESCE(((((t3.person_sn || ' '::text) || t3.person_fn) || ' '::text) || t3.person_pn), ''::text) AS resp_name
   FROM ((((( SELECT a_lang.id_object AS id_lang,
            h_person.id_person,
            h_person.id_resp
           FROM xm.h_person,
            xm.a_lang
          WHERE ((h_person.id_person > 0) AND (a_lang.id_object > 0))) a1
     LEFT JOIN ( SELECT h_event_person.id_person_event,
            h_event_person.id_person
           FROM xm.h_event_person
          WHERE (h_event_person.id_person > 0)) a2 ON ((a1.id_person = a2.id_person)))
     LEFT JOIN ( SELECT h_event_person.id_person_event,
            h_event_person.id_person
           FROM xm.h_event_person
          WHERE (h_event_person.id_person > 0)) a3 ON ((a1.id_resp = a2.id_person)))
     LEFT JOIN xm.h_event_person_txt t2 ON (((a2.id_person_event = t2.id_person_event) AND (a1.id_lang = t2.id_lang))))
     LEFT JOIN xm.h_event_person_txt t3 ON (((a3.id_person_event = t3.id_person_event) AND (a1.id_lang = t3.id_lang))))
  WHERE ((a2.id_person_event IS NOT NULL) OR (a3.id_person_event IS NOT NULL))
  ORDER BY a1.id_lang, a1.id_person, a2.id_person_event;