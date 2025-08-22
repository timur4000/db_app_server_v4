CREATE FUNCTION fx.text_or_null(v_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
 RETURN ( CASE WHEN v_text IS NULL THEN 'NULL'::TEXT ELSE v_text END );
END;
$$;