CREATE FUNCTION fn.date_to_int(p_date timestamp without time zone) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN

  CAST
  (
  to_char((p_date) :: TIMESTAMP, 'yyyymmdd') AS INTEGER
  );

END;
$$;