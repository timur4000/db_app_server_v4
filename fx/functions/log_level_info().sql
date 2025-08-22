CREATE FUNCTION fx.log_level_info() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ('info');
END;
$$;