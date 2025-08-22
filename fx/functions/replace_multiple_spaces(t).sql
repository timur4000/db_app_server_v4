CREATE FUNCTION fx.replace_multiple_spaces(v_text text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (trim(regexp_replace(v_text, '\s+', ' ', 'g')));
END;
$$;