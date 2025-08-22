CREATE FUNCTION fn.contract_type_unknown() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 0;
END;
$$;