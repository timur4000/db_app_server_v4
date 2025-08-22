CREATE FUNCTION fn.round2(v_num numeric) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN CAST(v_num AS decimal(19,2));
END;
$$;