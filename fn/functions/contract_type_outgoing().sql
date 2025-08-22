CREATE FUNCTION fn.contract_type_outgoing() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 2;
END;
$$;