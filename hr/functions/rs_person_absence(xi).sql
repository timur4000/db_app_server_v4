CREATE FUNCTION hr.rs_person_absence(v_time timestamp without time zone, i_lang integer) RETURNS TABLE("IdPerson" integer, "IdAbsence" integer, "NameAbsence" text, "DateStart" text, "DateEnd" text)
    LANGUAGE plpgsql
    AS $$ ----- Список пользователей у которых имеется запланированное отсутствие на выбранный момент времени -----

DECLARE 

    z_time TIMESTAMP := v_time;

BEGIN

  RETURN QUERY
    
      SELECT b."IdPerson", b."IdAbsence", b."NameAbsence"::TEXT, b."DateStart", b."DateEnd" FROM
      
      (
      SELECT id_person, MAX(id_row) AS id_row FROM xm.h_absence 
       WHERE xm.f_where(z_time, d_start, d_end)
       -------- WHERE  d_start <= v_time AND d_end > v_time
       GROUP BY id_person ORDER BY id_person
      ) a 
    
      INNER JOIN xm.rs_person_absence(i_lang) b ON a.id_row = b."IdRow" AND a.id_person = b."IdPerson"
      
      ORDER BY a.id_person;

END;
$$;