CREATE FUNCTION fd.get_minute_without_seconds(v_time timestamp without time zone) RETURNS timestamp without time zone
    LANGUAGE plpgsql
    AS $$

BEGIN

  RETURN
  (
  date_trunc('minutes', v_time)
  );

END;
$$;