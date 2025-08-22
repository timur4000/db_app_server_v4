CREATE FUNCTION fx.check_collection_is_not_null(v_json_collection_of_objects text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN (COALESCE(v_json_collection_of_objects, '[]'::TEXT));
END;
$$;