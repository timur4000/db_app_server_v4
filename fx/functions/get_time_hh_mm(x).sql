CREATE FUNCTION fx.get_time_hh_mm(v_date timestamp without time zone) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_result TEXT := '';

BEGIN

  x_result := RIGHT(to_char(v_date, 'yyyy-mm-dd HH24:MI'), 5);

  RETURN COALESCE(x_result, '');

END;
$$;