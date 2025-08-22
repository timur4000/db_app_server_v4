CREATE FUNCTION hr.rs_arrivals_and_departures_v1(i_lang integer) RETURNS TABLE("IdRow" bigint, "IdPerson" integer, "DateEvent" date, "IdAction" integer, "NameAction" text, "TimeAtWorkSeconds" integer, "TimeAtWorkAsText" text, "DateEventAsText" text, "TimeEventAsText" text, "SurName" text, "FirstName" text)
    LANGUAGE plpgsql
    AS $$ 

DECLARE 

   x1 integer = 0;

BEGIN

 RETURN QUERY
    
 SELECT 

    a.id_row       AS  "IdRow",

    a.id_person    AS "IdPerson",                    

    date(a.d_row)  AS "DateEvent",

    a.id_antenna   AS "IdAction",

    b.f_name       AS "NameAction",

    a.time_at_work AS "TimeAtWorkSeconds",

    fx.seconds_to_hh_mm_ss(a.time_at_work)           AS "TimeAtWorkAsText",

    fx.date_to_string_seconds(a.d_row)               AS "DateEventAsText",

    "right"(fx.date_to_string_seconds(a.d_row), 8)   AS "TimeEventAsText",

    c."SurName",

    c."FirstName"

   FROM hr.k_antenna a
     
   INNER JOIN xc.rs_antenna_v1(i_lang)  b ON a.id_antenna = b.id_object

   INNER JOIN xm.rs_person_names_v1(i_lang) c ON a.id_person = c."IdPerson"

   WHERE a.id_row_prev > 0

   ORDER BY a.id_person, a.id_row;

END;
$$;