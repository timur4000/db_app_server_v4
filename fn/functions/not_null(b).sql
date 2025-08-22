CREATE FUNCTION fn.not_null(v_number bigint) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
BEGIN
 RETURN COALESCE(v_number, 0);
END;
$$;