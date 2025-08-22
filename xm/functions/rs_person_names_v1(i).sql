CREATE FUNCTION xm.rs_person_names_v1(v_id_lang integer) RETURNS TABLE("IdPerson" integer, "SurName" text, "FirstName" text, "Patronymic" text, "UserNote" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

  x_empty TEXT := ''::TEXT;

BEGIN

v_id_lang   := COALESCE(v_id_lang,   0);

RETURN QUERY
SELECT 

  a1.id_person as "IdPerson",
  COALESCE(a2.person_sn, x_empty)  as "SurName",
  COALESCE(a2.person_fn, x_empty)  as "FirstName",
  COALESCE(a2.person_pn, x_empty)  as "Patronymic",
  COALESCE(a2.f_note,    x_empty)  as "UserNote"

FROM xm.h_person a1

LEFT JOIN (select * from xm.h_person_txt where id_lang = v_id_lang order by id_person) a2 ON a1.id_person  = a2.id_person
  
ORDER BY a1.id_person;


END; $$;