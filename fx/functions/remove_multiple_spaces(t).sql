CREATE FUNCTION fx.remove_multiple_spaces(v_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ((regexp_replace(v_text, '\s+', ' ', 'g')));
END;
$$;