CREATE FUNCTION fn.server_timezone_hour() RETURNS numeric
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (SELECT ROUND(EXTRACT(TIMEZONE FROM NOW()) / 3600.0, 1));
END;
$$;