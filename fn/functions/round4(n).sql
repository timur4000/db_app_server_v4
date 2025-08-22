CREATE FUNCTION fn.round4(v_num numeric) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN CAST(v_num AS decimal(19,4));
END;
$$;