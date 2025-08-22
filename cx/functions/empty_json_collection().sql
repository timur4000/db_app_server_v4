CREATE FUNCTION cx.empty_json_collection() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN '[]'::TEXT;
END;
$$;