CREATE FUNCTION fn.log_level_warning() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (3000000);
END;
$$;