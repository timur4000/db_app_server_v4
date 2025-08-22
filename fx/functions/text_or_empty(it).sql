CREATE FUNCTION fx.text_or_empty(v_id_object integer, v_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
 RETURN ( CASE WHEN COALESCE(v_id_object,0) < 1 THEN ''::TEXT ELSE COALESCE(v_text, ''::TEXT) END );
END;
$$;