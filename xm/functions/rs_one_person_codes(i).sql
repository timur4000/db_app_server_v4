CREATE FUNCTION xm.rs_one_person_codes(v_id_person integer) RETURNS TABLE("IdPerson" integer, "IdResp" integer, "IdCategory" integer, "IdUnit" integer, "IdPosition" integer, "IdCountry" integer, "IdNationality" integer, "IdStatus" integer, "IdReg" bigint, "UserTag" text, "UserBarcode" text, "UserRfid" text, "UserCode" text, "UserService" text, "UserLogin" text, "CodeCategory" text, "CodeUnit" text, "CodePosition" text, "FlagSa" integer)
    LANGUAGE plpgsql
    AS $$

DECLARE 

 x_id_entity_person_unit     INTEGER := xm.f_get_id_entity(0, cx.ce_unit());
 x_id_entity_person_category INTEGER := xm.f_get_id_entity(0, cx.ce_hr_cat());
 x_id_entity_person_position INTEGER := xm.f_get_id_entity(0, cx.ce_position());

BEGIN

RETURN QUERY ---- Список идентификаторов и кодов пользователя ----
SELECT
*  
FROM 

(

  SELECT * FROM 
  (
    SELECT

    b.id_person  AS "IdPerson",
    b.id_resp    as "IdResp",
    b.id_staff   as "IdCategory",
    b.id_unit    AS "IdUnit",
    b.id_pos     AS "IdPosition",
    b.id_country as "IdCountry",
    b.id_nat     as "IdNationality",
    b.id_status  as "IdStatus",
    b.id_reg     as "IdReg",

    b.f_tag      as "UserTag",
    b.f_bar      as "UserBarcode",
    b.f_rfid     as "UserRfid",
    b.f_code     as "UserCode",
    b.f_service  AS "UserService",     ---- Service Account Name ----

    b.f_login    AS "UserLogin",
    
    c1.f_code   as "CodeCategory",
    c2.f_code   AS "CodeUnit",
    c3.f_code   AS "CodePosition",

    fn.bool_to_int(b.flag_sa) as "FlagSa"

    FROM 
    (SELECT * FROM xm.h_person WHERE id_person = v_id_person) b
    INNER JOIN xc.c_hr_cat   c1 ON b.id_staff = c1.id_object
    INNER JOIN xc.c_unit     c2 ON b.id_unit  = c2.id_object
    INNER JOIN xc.c_position c3 ON b.id_pos   = c3.id_object
  ) a
  
) g;


END; $$;