CREATE FUNCTION fn.contract_type_incoming() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 1;
END;
$$;