CREATE FUNCTION cn.status_deleted() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 3;
END;
$$;