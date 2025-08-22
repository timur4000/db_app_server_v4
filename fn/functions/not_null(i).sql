CREATE FUNCTION fn.not_null(v_number integer) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
 RETURN COALESCE(v_number, 0);
END;
$$;