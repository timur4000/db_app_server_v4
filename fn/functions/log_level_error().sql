CREATE FUNCTION fn.log_level_error() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (6000000);
END;
$$;