CREATE FUNCTION fn.status_unknown() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 0;
END;
$$;