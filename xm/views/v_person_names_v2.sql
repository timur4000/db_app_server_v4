CREATE VIEW xm.v_person_names_v2 AS
 WITH t1 AS (
         SELECT a1.id_person,
            a2.id_object AS id_lang,
            a1.id_resp,
            a1.flag_sa
           FROM (( SELECT h_person.id_person,
                    h_person.id_status,
                    h_person.id_unit,
                    h_person.id_pos,
                    h_person.id_staff,
                    h_person.id_gen,
                    h_person.id_country,
                    h_person.id_nat,
                    h_person.id_resp,
                    h_person.id_reg,
                    h_person.flag_sa,
                    h_person.d_birth,
                    h_person.f_login,
                    h_person.f_pwd_hash,
                    h_person.f_salt_hash,
                    h_person.f_bar,
                    h_person.f_rfid,
                    h_person.f_passport,
                    h_person.f_code,
                    h_person.f_tag,
                    h_person.f_service
                   FROM xm.h_person
                  WHERE (h_person.id_person > 0)) a1
             CROSS JOIN ( SELECT a_lang.id_object,
                    a_lang.f_code,
                    a_lang.f_rank,
                    a_lang.f_tag,
                    a_lang.f_priority
                   FROM xm.a_lang
                  WHERE (a_lang.id_object > 0)) a2)
          ORDER BY a1.id_person, a2.id_object
        )
 SELECT t1.id_person,
    t1.id_lang,
    t1.id_resp,
    t1.flag_sa,
        CASE
            WHEN t1.flag_sa THEN COALESCE(t3.person_sn, ''::text)
            ELSE COALESCE(t2.person_sn, ''::text)
        END AS person_sn,
        CASE
            WHEN t1.flag_sa THEN COALESCE(t3.person_fn, ''::text)
            ELSE COALESCE(t2.person_fn, ''::text)
        END AS person_fn,
        CASE
            WHEN t1.flag_sa THEN COALESCE(t3.person_pn, ''::text)
            ELSE COALESCE(t2.person_pn, ''::text)
        END AS person_pn
   FROM ((t1
     LEFT JOIN xm.h_person_txt t2 ON (((t1.id_person = t2.id_person) AND (t1.id_lang = t2.id_lang))))
     LEFT JOIN xm.h_person_txt t3 ON (((t1.id_resp = t3.id_person) AND (t1.id_lang = t3.id_lang))));