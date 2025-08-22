CREATE FUNCTION fx.log_level_warning() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ('warning');
END;
$$;