CREATE FUNCTION cn.log_level_debug() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 2000000;
END;
$$;