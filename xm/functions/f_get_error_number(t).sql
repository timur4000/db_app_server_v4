CREATE FUNCTION xm.f_get_error_number(return_code_json text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
  result INTEGER;
BEGIN
      SELECT value INTO result FROM json_each_text(return_code_json::JSON) WHERE key = 'Number'; RETURN COALESCE(result, 0);
END;
$$;