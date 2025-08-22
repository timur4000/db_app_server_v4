CREATE FUNCTION hr.f_employee_absent(v_date date) RETURNS TABLE(d_date date, id_person integer, is_permitted integer)
    LANGUAGE plpgsql
    AS $$

DECLARE  x_time TIMESTAMP := CURRENT_TIMESTAMP;

BEGIN

  IF v_date > CURRENT_DATE THEN  v_date := CURRENT_DATE;  END IF;

  IF v_date < CURRENT_DATE THEN  x_time := v_date;        END IF;

  RETURN QUERY  ---- Функция выдаёт список пользователей которые не пришли на работу в указанный день ----

    SELECT  
    
    DISTINCT
  
        v_date          AS d_date,
  
        a."IdPerson"    AS id_person,

        CASE WHEN f.id_row IS NULL THEN 0 ELSE 1 END AS is_permitted 
  
    FROM

    xm.v_hr_active_v1 a

    LEFT JOIN     
    (SELECT "IdPerson" FROM hr.v_timeliness_v1 WHERE "DateEvent" = v_date) b  
    ON a."IdPerson" = b."IdPerson"

    LEFT JOIN xm.h_absence f ON a."IdPerson" = f.id_person AND f.d_start <= x_time AND f.d_end > x_time

    WHERE b."IdPerson" IS NULL; 
  
END;
$$;