CREATE FUNCTION fx.log_level_debug() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ('debug');
END;
$$;