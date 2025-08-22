CREATE FUNCTION cx.group_code_list_of_objects() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN ('list_of_objects'::TEXT);
END;
$$;