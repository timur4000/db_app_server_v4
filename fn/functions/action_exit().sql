CREATE FUNCTION fn.action_exit() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (2);
END;
$$;