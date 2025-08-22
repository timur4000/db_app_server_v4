CREATE FUNCTION hr.f_latecomers(v_date date) RETURNS TABLE(d_date date, id_person integer)
    LANGUAGE plpgsql
    AS $$

---- DECLARE  x INTEGER := 0;

BEGIN

  RETURN QUERY  ---- Функция выдаёт список пользователей которые пришли на работу с опозданием ----

    SELECT 
  
        "DateEvent" AS d_date,
  
        "IdPerson"  AS id_person
  
    FROM
       
        hr.v_timeliness_v1 a 
  
    WHERE 
    
    a."DateEvent" = v_date 
    AND 
    a."LateSeconds" > 0;
    
END;
$$;


ALTER FUNCTION hr.f_latecomers(v_date date) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;