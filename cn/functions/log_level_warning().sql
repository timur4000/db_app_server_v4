CREATE FUNCTION cn.log_level_warning() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 5000000;
END;
$$;