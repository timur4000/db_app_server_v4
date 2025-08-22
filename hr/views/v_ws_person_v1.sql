CREATE VIEW hr.v_ws_person_v1 AS
 SELECT a."IdPerson",
    a."IdStatus",
    a."IdUnit",
    a."IdPosition",
    a."IdCategory",
    a."IdGender",
    a."DateBirth",
    a."UserAge",
    (((EXTRACT(year FROM age((CURRENT_DATE)::timestamp with time zone, (a."DateBirth")::timestamp with time zone)) || ' y. '::text) || EXTRACT(month FROM age((CURRENT_DATE)::timestamp with time zone, (a."DateBirth")::timestamp with time zone))) || ' m.'::text) AS "UserAgeText",
    c.id_work_shift AS "IdWorkShift",
    c.f_code AS "CodeWorkShift"
   FROM ((xm.v_person_v1 a
     LEFT JOIN hr.ws_person b ON ((a."IdPerson" = b.id_person)))
     JOIN hr.ws_main c ON ((c.id_work_shift = COALESCE(b.id_work_shift, 0))))
  ORDER BY a."IdPerson";