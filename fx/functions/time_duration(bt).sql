CREATE FUNCTION fx.time_duration(v_seconds bigint, v_sep text DEFAULT '.'::text) RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE

   x_diff INTERVAL;

BEGIN

  x_diff := ABS(v_seconds) * '1 second'::INTERVAL;

  RETURN 

        EXTRACT(DAY    FROM x_diff) || ' d' ||  v_sep || ' ' ||
        EXTRACT(HOUR   FROM x_diff) || ' h' ||  v_sep || ' ' ||
        EXTRACT(minute FROM x_diff) || ' m' ||  TRIM(v_sep); 

END;
$$;