CREATE FUNCTION fx.add_leading_zeros(v_number integer, v_zeros integer) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
  result TEXT;
BEGIN
  -- convert the number to text and pad it with zeros on the left
  result := lpad(v_number :: TEXT, v_zeros, '0');
  -- return the result
  RETURN result;
END;
$$;