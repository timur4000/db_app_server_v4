CREATE FUNCTION cx.empty_string() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN '';
END;
$$;