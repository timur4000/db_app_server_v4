CREATE FUNCTION fn.log_level_info() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (1000000);
END;
$$;