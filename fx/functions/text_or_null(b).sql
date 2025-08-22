CREATE FUNCTION fx.text_or_null(v_number bigint) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
 RETURN ( CASE WHEN v_number IS NULL THEN 'NULL'::TEXT ELSE v_number::TEXT END );
END;
$$;