CREATE FUNCTION fn.asset_separable_real() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (2);
END;
$$;