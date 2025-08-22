CREATE VIEW xm.v_person_v1 AS
 SELECT a1.id_person AS "IdUser",
    a1.id_person AS "IdPerson",
    a1.id_status AS "IdStatus",
    a1.id_unit AS "IdUnit",
    a1.id_pos AS "IdPosition",
    a1.id_staff AS "IdCategory",
    a1.id_gen AS "IdGender",
    a1.id_country AS "IdCountry",
    a1.id_nat AS "IdNationality",
    a1.id_reg AS "IdReg",
    a1.id_resp AS "IdResp",
    ((a1.f_login <> ''::text))::integer AS "HasLogin",
    (sign((COALESCE(r1.id_person, 0))::double precision))::integer AS "HasRole",
    (a1.flag_sa)::integer AS "FlagSa",
    (1 - ((a1.flag_sa OR (a1.id_resp <> 0)))::integer) AS "FlagHr",
    (date_part('YEAR'::text, age((a1.d_birth)::timestamp without time zone)))::integer AS "UserAge",
    a1.d_birth AS "DateBirth",
    a1.f_code AS "UserCode",
    a1.f_rfid AS "UserRfid",
    a1.f_login AS "UserLogin",
    a1.f_bar AS "UserBarcode",
    a1.f_passport AS "UserPassport",
    a1.f_tag AS "UserTag"
   FROM (xm.h_person a1
     LEFT JOIN ( SELECT DISTINCT k_role_person.id_person
           FROM xm.k_role_person
          WHERE ((k_role_person.id_role > 0) AND (k_role_person.id_person > 0))) r1 ON ((a1.id_person = r1.id_person)))
  WHERE (a1.id_person > 0)
  ORDER BY a1.id_person;