CREATE FUNCTION fn.status_locked() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 2;
END;
$$;