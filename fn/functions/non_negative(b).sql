CREATE FUNCTION fn.non_negative(v_number bigint) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (  CASE WHEN v_number > 0 THEN v_number ELSE 0 END  );
END;
$$;