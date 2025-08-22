CREATE FUNCTION hr.f_employee_arrived_on_time(v_date date) RETURNS TABLE(d_date date, id_person integer)
    LANGUAGE plpgsql
    AS $$

---- DECLARE  x INTEGER := 0;

BEGIN

  RETURN QUERY  ---- Функция выдаёт список идентификаторов персон которые пришли на работу вовремя ----

    SELECT 
  
        "DateEvent" AS d_date,
  
        "IdPerson"  AS id_person
  
    FROM
       
        hr.v_timeliness_v1 a 
  
    WHERE  a."DateEvent" = v_date AND a."LateSeconds" = 0;
    
END;
$$;