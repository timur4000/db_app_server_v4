CREATE FUNCTION fn.action_entry() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (1);
END;
$$;