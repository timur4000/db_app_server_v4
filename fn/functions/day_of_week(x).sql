CREATE FUNCTION fn.day_of_week(v_date_time timestamp without time zone) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN extract(isodow from v_date_time);
END;
$$;