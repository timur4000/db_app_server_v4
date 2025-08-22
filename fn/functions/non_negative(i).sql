CREATE FUNCTION fn.non_negative(v_number integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (  CASE WHEN v_number > 0 THEN v_number ELSE 0 END  );
END;
$$;