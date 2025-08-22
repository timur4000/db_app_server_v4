CREATE FUNCTION cx.group_code_one_object() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ('one_object'::TEXT);
END;
$$;