CREATE FUNCTION fx.time_duration(v_start timestamp without time zone, v_end timestamp without time zone, v_sep text DEFAULT '.'::text) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE

   x_diff INTERVAL;

BEGIN

  IF ( v_start IS NULL ) OR ( v_end IS NULL ) THEN  RETURN '';  END IF;

  IF v_start >= v_end THEN                          RETURN '';  END IF;

  x_diff := v_end - v_start;

  RETURN 

        EXTRACT(DAY    FROM x_diff) || ' d' ||  v_sep || ' ' ||
        EXTRACT(HOUR   FROM x_diff) || ' h' ||  v_sep || ' ' ||
        EXTRACT(minute FROM x_diff) || ' m' ||  TRIM(v_sep); 

END;
$$;