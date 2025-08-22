CREATE FUNCTION fb.convert_integer_to_boolean(v_integer bigint, value_if_null boolean DEFAULT NULL::boolean) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

BEGIN
 
  IF v_integer IS NULL THEN
     RETURN value_if_null;
  END IF;

  RETURN (v_integer != 0);

END;
$$;