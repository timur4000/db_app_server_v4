CREATE FUNCTION fx.date_to_string_seconds(p_date timestamp without time zone) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN COALESCE(to_char((p_date) :: TIMESTAMP, 'yyyy-mm-dd HH24:MI:SS'), '');

END;
$$;