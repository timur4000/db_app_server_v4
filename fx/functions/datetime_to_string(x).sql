CREATE FUNCTION fx.datetime_to_string(p_date timestamp without time zone) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF p_date IS NULL THEN RETURN ''; END IF;

  RETURN

  to_char((p_date) :: TIMESTAMP, 'yyyy-mm-dd HH24:MI:SS');


END;
$$;