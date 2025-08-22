CREATE FUNCTION xm.rs_one_person_data(v_id_person integer, v_id_lang integer DEFAULT 0) RETURNS TABLE("IdPerson" integer, "IdLanguage" integer, "IdCategory" integer, "IdUnit" integer, "IdPosition" integer, "IdResp" integer, "IdReg" bigint, "IdStatus" integer, "FlagSa" integer, "FlagHr" integer, "CodeCategory" text, "CodeUnit" text, "CodePosition" text, "CodeLanguage" text, "SurName" text, "FirstName" text, "Patronymic" text, "NameOfPerson" text, "NameCategory" text, "NameUnit" text, "NamePosition" text)
    LANGUAGE plpgsql
    AS $$

DECLARE 

 x_id_entity_person_unit     INTEGER := xm.f_get_id_entity (0, cx.ce_unit()     );
 x_id_entity_person_category INTEGER := xm.f_get_id_entity (0, cx.ce_hr_cat()   );
 x_id_entity_person_position INTEGER := xm.f_get_id_entity (0, cx.ce_position() );

BEGIN

RETURN QUERY
SELECT 
g."IdPerson",
g."IdLanguage",

g."IdCategory",
g."IdUnit",
g."IdPosition",

g."IdResp",
g."IdReg",
g."IdStatus",

g."FlagSa",
g."FlagHr",

g."CodeCategory"    , 
g."CodeUnit"        , 
g."CodePosition"    , 

g."CodeLanguage",
COALESCE(b."SurName",    '')    AS "SurName",
COALESCE(b."FirstName",  '')    AS "FirstName",
COALESCE(b."Patronymic", '')    AS "Patronymic",

COALESCE(b."SurName", '') || ' ' || COALESCE(b."FirstName", '') || ' ' || COALESCE(b."Patronymic", '') as "NameOfPerson",

COALESCE(cs_category."NameCategory",     '')         AS "NameCategory",
COALESCE(cs_unit."NameUnit",             '')         AS "NameUnit",
COALESCE(cs_position."NamePosition",     '')         AS "NamePosition"
 
FROM 

(

  SELECT * FROM 
  
  (
    SELECT 
    
    b.id_person AS "IdPerson",
    b.id_staff  as "IdCategory",
    b.id_unit   AS "IdUnit",
    b.id_pos    AS "IdPosition",

    b.id_resp   AS "IdResp",
    b.id_reg    AS "IdReg",
    b.id_status as "IdStatus",
    
    fn.bool_to_int(b.flag_sa)       as "FlagSa",
    fn.bool_to_int(NOT (b.flag_sa)) as "FlagHr",

    c1.f_code   as "CodeCategory",
    c2.f_code   AS "CodeUnit",
    c3.f_code   AS "CodePosition" 
    
    FROM 
    (SELECT * FROM xm.h_person WHERE id_person = v_id_person) b
    INNER JOIN xc.c_hr_cat   c1 ON b.id_staff = c1.id_object
    INNER JOIN xc.c_unit     c2 ON b.id_unit  = c2.id_object
    INNER JOIN xc.c_position c3 ON b.id_pos   = c3.id_object
  ) a
  
  CROSS JOIN (SELECT id_object as "IdLanguage", f_code AS "CodeLanguage" FROM xm.a_lang where id_object > 0) f

) g


LEFT JOIN 
(
  SELECT 
  id_lang   as "IdLanguage",
  person_sn as "SurName", 
  person_fn as "FirstName", 
  person_pn as "Patronymic" 
  FROM xm.h_person_txt WHERE id_person = v_id_person
) b 
on g."IdLanguage" = b."IdLanguage"


LEFT JOIN (SELECT id_object as "IdObject", id_lang as "IdLanguage", /*id_lang || '  ' ||*/ f_name as "NameCategory" FROM xc.t_classifier WHERE id_entity = x_id_entity_person_category) cs_category
ON g."IdLanguage" = cs_category."IdLanguage" AND g."IdCategory" = cs_category."IdObject"

LEFT JOIN (SELECT id_object as "IdObject", id_lang as "IdLanguage", /*id_lang || '  ' ||*/ f_name as "NameUnit"    FROM xc.t_classifier WHERE id_entity = x_id_entity_person_unit) cs_unit
ON g."IdLanguage" = cs_unit."IdLanguage" AND g."IdUnit" = cs_unit."IdObject"

LEFT JOIN (SELECT id_object as "IdObject", id_lang as "IdLanguage", /*id_lang || '  ' ||*/ f_name as "NamePosition"    FROM xc.t_classifier WHERE id_entity = x_id_entity_person_position) cs_position
ON g."IdLanguage" = cs_position."IdLanguage" AND g."IdUnit" = cs_position."IdObject"


WHERE  g."IdLanguage" = v_id_lang OR v_id_lang < 1;

END; $$;