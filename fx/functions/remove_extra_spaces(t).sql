CREATE FUNCTION fx.remove_extra_spaces(v_input text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
BEGIN
RETURN (trim(regexp_replace(v_text, '\s+', ' ', 'g')));
END;
$$;