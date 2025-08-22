CREATE FUNCTION fx.get_file_name_without_ext(v_file_name text) RETURNS text
    LANGUAGE plpgsql
    AS $_$
BEGIN

  v_file_name := REGEXP_REPLACE(COALESCE(REPLACE(v_file_name, '/', '\'), ''), '^(.*\\)', '');

  v_file_name := REGEXP_REPLACE(v_file_name, '\.[^.]*$', '');

  RETURN v_file_name;

END;
$_$;