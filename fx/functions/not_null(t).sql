CREATE FUNCTION fx.not_null(v_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
 RETURN TRIM(COALESCE(v_text, ''::TEXT));
END;
$$;