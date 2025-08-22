CREATE FUNCTION fb.decimal_is_integer(v_value numeric) RETURNS boolean
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result BOOLEAN := (v_value IS NOT NULL) AND (v_value = CAST(v_value AS BIGINT));

BEGIN
 
  RETURN v_result;

END;
$$;