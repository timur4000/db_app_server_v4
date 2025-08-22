CREATE FUNCTION cn.log_level_info() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 1000000;
END;
$$;