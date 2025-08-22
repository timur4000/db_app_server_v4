CREATE FUNCTION fx.get_file_ext(v_file_name text) RETURNS text
    LANGUAGE plpgsql
    AS $_$
BEGIN

  RETURN COALESCE(SUBSTRING(v_file_name FROM '\.([^\.]*)$'), '');

END;
$_$;