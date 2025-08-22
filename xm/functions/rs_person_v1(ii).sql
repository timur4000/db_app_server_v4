CREATE FUNCTION xm.rs_person_v1(v_id_lang integer, v_id_person integer DEFAULT 0) RETURNS TABLE("IdUser" integer, "IdPerson" integer, "IdStatus" integer, "IdUnit" integer, "IdPosition" integer, "IdCategory" integer, "IdGender" integer, "IdCountry" integer, "IdNationality" integer, "IdReg" bigint, "IdResp" integer, "HasLogin" integer, "HasRole" integer, "FlagSa" integer, "FlagHr" integer, "UserAge" integer, "DateBirth" date, "UserCode" text, "UserRfid" text, "UserLogin" text, "UserBarcode" text, "UserPassport" text, "UserTag" text, "IdAbsence" integer, "SurName" text, "FirstName" text, "Patronymic" text, "UserNote" text, "UserService" text, "CodeUnit" text, "NameUnit" text, "PathUnit" text, "LineUnit" text, "CodeCategory" text, "NameCategory" text, "NamePosition" text, "RankPosition" text, "NameCountry" text, "NameNationality" text, "NameGender" text, "NameStatus" text, "UserRank" text)
    LANGUAGE plpgsql
    AS $$

DECLARE ---- Список учётных записей ----

  x_empty TEXT := ''::TEXT;

BEGIN

v_id_person := COALESCE(v_id_person, 0);
v_id_lang   := COALESCE(v_id_lang,   0);

RETURN QUERY
SELECT 

  a1.*,

  COALESCE(absence.id_absence, 0) as "IdAbsence",

  ---- Если это служебная учётная запись, то выводим Ф. И. О. ответственного лица ----
  CASE WHEN a1."FlagHr" > 0 THEN COALESCE(a2.person_sn, x_empty) ELSE COALESCE(b1.person_sn, x_empty) END   as "SurName",
  
  CASE WHEN a1."FlagHr" > 0 THEN COALESCE(a2.person_fn, x_empty) ELSE COALESCE(b1.person_fn, x_empty) END   as "FirstName",
  
  CASE WHEN a1."FlagHr" > 0 THEN COALESCE(a2.person_pn, x_empty) ELSE COALESCE(b1.person_pn, x_empty) END   as "Patronymic",
  
  COALESCE(a2.f_note,    x_empty) as "UserNote",

  ---- Если это служебная учётная запись, то выводим описание учётной записи ----
  CASE WHEN a1."FlagSa" > 0 THEN COALESCE(a2.f_service, 'Service account') ELSE x_empty END as "UserService",


  a3.f_code      as "CodeUnit",
  a3.f_name      as "NameUnit",
  a3.path_object as "PathUnit",
  a3.line_parent as "LineUnit",

  a5.f_code      as "CodeCategory",
  a5.f_name      as "NameCategory",

  a4.f_name      as "NamePosition",
  a4.f_rank      as "RankPosition",

  a6.f_name      as "NameCountry",
  a7.f_name      as "NameNationality",
  a8.f_name      as "NameGender",
  a9.f_name      as "NameStatus",

  a1."FlagSa"::TEXT || '-' || a3.path_object || '-' || a4.f_rank || '-' || COALESCE(a2.person_sn, x_empty) || ' ' || COALESCE(a2.person_fn, x_empty) || ' ' || a1."IdPerson"::TEXT as "UserRank"

FROM xm.v_person_v1 a1

LEFT JOIN (select * from xm.h_person_txt where id_lang = v_id_lang order by id_person) a2 ON a1."IdPerson"  = a2.id_person
  
LEFT JOIN (select * from xm.h_person_txt where id_lang = v_id_lang order by id_person) b1 ON a1."IdResp"    = b1."id_person" AND a1."IdResp" > 0 AND a1."FlagSa" > 0

INNER JOIN xc.rs_unit_v1        (v_id_lang)   a3 ON a1."IdUnit"         = a3.id_object     
INNER JOIN xc.rs_position_v1    (v_id_lang)   a4 ON a1."IdPosition"     = a4.id_object
INNER JOIN xc.rs_hr_cat_v1      (v_id_lang)   a5 ON a1."IdCategory"     = a5.id_object

INNER JOIN xc.rs_country_v1     (v_id_lang)   a6 ON a1."IdCountry"      = a6.id_object
INNER JOIN xc.rs_nationality_v1 (v_id_lang)   a7 ON a1."IdNationality"  = a7.id_object
INNER JOIN xc.rs_gender_v1      (v_id_lang)   a8 ON a1."IdGender"       = a8.id_object
INNER JOIN xc.rs_status_v1      (v_id_lang)   a9 ON a1."IdStatus"       = a9.id_object

LEFT JOIN xm.v_absence_now_v1 absence  ON a1."IdPerson" = absence.id_person

WHERE (a1."IdPerson" = v_id_person) OR (v_id_person < 1);


END; $$;