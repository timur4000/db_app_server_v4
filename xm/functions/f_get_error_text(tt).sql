CREATE FUNCTION xm.f_get_error_text(return_code_json text, v_field text DEFAULT 'Message'::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
  result TEXT;
BEGIN

SELECT value INTO result
FROM json_each_text(return_code_json::JSON)
WHERE lower(key) ILIKE lower(v_field);

RETURN COALESCE(result, ''::TEXT);

END;
$$;