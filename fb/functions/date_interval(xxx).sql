CREATE FUNCTION fb.date_interval(v_start timestamp without time zone, v_end timestamp without time zone, v_time timestamp without time zone DEFAULT NULL::timestamp without time zone) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN

  v_time := COALESCE( v_time, CURRENT_TIMESTAMP );

  IF (v_start <= v_time) AND (v_end > v_time) THEN 
     RETURN TRUE;
  END IF;   

  RETURN FALSE;
  
END;
$$;