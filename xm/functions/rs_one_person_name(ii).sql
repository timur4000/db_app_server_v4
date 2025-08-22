CREATE FUNCTION xm.rs_one_person_name(v_id_person integer, v_id_lang integer DEFAULT 0) RETURNS TABLE("IdPerson" integer, "IdLanguage" integer, "CodeLanguage" text, "Rank" text, "Priority" text, "SurName" text, "FirstName" text, "Patronymic" text, "PersonName" text, "Note" text)
    LANGUAGE plpgsql
    AS $$
DECLARE 
  
  x_id_responsible_person INTEGER; x_login TEXT;
  
BEGIN

---- Если второй аргумент равен нулю, то следует вывести данные на языке по умолчанию ----
IF ( xn.bool_sys_ml_enabled() = FALSE ) OR (v_id_lang < 1) THEN v_id_lang := xn.int4_sys_ml_default_language(); END IF;

IF v_id_lang IS NULL THEN ---- Если второй аргумент = NULL тогда будут выданы имена персоны на всех языках ----
   v_id_lang := 0; 
END IF;


select id_resp, f_login INTO x_id_responsible_person, x_login FROM xm.h_person WHERE id_person = v_id_person;

IF x_id_responsible_person > 0 THEN ---- Если есть ответственный за эту учётную запись то выведем имя ответственного ----
   v_id_person := x_id_responsible_person;
END IF;

/*
IF x_id_responsible_person = 0 AND x_login = xn.text_sys_builtin_administrator() THEN
  RETURN ''::TEXT;
END IF;
*/


RETURN QUERY
SELECT 
  
g."IdPerson",
g."IdLanguage",
g."CodeLanguage",

g."Rank",
g."Priority",

COALESCE (b."SurName",    '')  AS "SurName",
COALESCE (b."FirstName",  '')  AS "FirstName",
COALESCE (b."Patronymic", '')  AS "Patronymic",

COALESCE (b."SurName", '') || ' ' || COALESCE(b."FirstName", '') || ' ' || COALESCE(b."Patronymic", '') as "PersonName",

COALESCE (b."Note", '')  AS "Note"
 
FROM 

(

  SELECT
    v_id_person AS "IdPerson",
    id_object   as "IdLanguage",
    f_code      AS "CodeLanguage",
    f_rank      as "Rank",
    f_priority  as "Priority"
  FROM xm.rs_lang()

) g

LEFT JOIN 
(
  SELECT 
  id_lang   as "IdLanguage",
  person_sn as "SurName", 
  person_fn as "FirstName", 
  person_pn as "Patronymic",
  f_note    as "Note"
  FROM xm.h_person_txt WHERE id_person = v_id_person
) b

  ON g."IdLanguage" = b."IdLanguage"
  
  
WHERE  g."IdLanguage" = v_id_lang OR v_id_lang < 1

ORDER BY g."Priority", g."CodeLanguage";

END; $$;