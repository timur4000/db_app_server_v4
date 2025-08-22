CREATE FUNCTION fx.date_to_string(p_date timestamp without time zone) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN  COALESCE(to_char((p_date) :: TIMESTAMP, 'yyyy-mm-dd'), '');


END;
$$;