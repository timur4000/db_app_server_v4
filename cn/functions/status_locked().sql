CREATE FUNCTION cn.status_locked() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 2;
END;
$$;