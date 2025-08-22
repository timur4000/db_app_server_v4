CREATE FUNCTION xm.rs_person_absence_time(v_time timestamp with time zone, v_id_lang integer, v_code_lang text DEFAULT ''::text) RETURNS TABLE("IdPerson" integer, "IdAbsence" integer, "NameAbsence" text, "DateStart" text, "DateEnd" text)
    LANGUAGE plpgsql
    AS $$ ----- Список персон у которых имеется запланированное отсутствие на выбранный момент времени -----

DECLARE 

    z_time TIMESTAMP := fd.time_without_tz( v_time );

BEGIN

  RETURN QUERY SELECT * FROM xm.rs_person_absence_time(z_time, v_id_lang, v_code_lang) ORDER BY "IdPerson";   

END;
$$;