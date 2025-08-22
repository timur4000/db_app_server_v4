CREATE FUNCTION fn.file_type_text() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 3;
END;
$$;