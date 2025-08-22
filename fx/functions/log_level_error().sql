CREATE FUNCTION fx.log_level_error() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ('error');
END;
$$;