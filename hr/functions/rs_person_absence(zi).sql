CREATE FUNCTION hr.rs_person_absence(v_time timestamp with time zone, i_lang integer) RETURNS TABLE("IdPerson" integer, "IdAbsence" integer, "NameAbsence" text, "DateStart" text, "DateEnd" text)
    LANGUAGE plpgsql
    AS $$ ----- Список пользователей у которых имеется запланированное отсутствие на выбранный момент времени -----

DECLARE   z_time TIMESTAMP := fd.time_without_tz( v_time );

BEGIN  RETURN QUERY SELECT * FROM hr.rs_person_absence(z_time, i_lang) ORDER BY "IdPerson"; END; $$;