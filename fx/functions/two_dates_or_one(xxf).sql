CREATE FUNCTION fx.two_dates_or_one(v_start timestamp without time zone, v_end timestamp without time zone, v_empty_string boolean DEFAULT false) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN   fx.two_dates_or_one(v_start::DATE, v_end::DATE, v_empty_string);

END;
$$;