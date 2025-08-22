CREATE FUNCTION fn.select_non_zero(v_number1 integer, v_number2 integer) RETURNS integer
    LANGUAGE plpgsql IMMUTABLE
    AS $$
BEGIN
  RETURN CASE WHEN v_number1 = 0 THEN v_number2 ELSE v_number1 END;
END;
$$;