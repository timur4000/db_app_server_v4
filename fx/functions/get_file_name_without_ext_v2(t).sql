CREATE FUNCTION fx.get_file_name_without_ext_v2(v_file_name text) RETURNS text
    LANGUAGE plpgsql
    AS $_$
BEGIN

  v_file_name := REGEXP_REPLACE(COALESCE(REPLACE(v_file_name, '\', '/'), ''), '^.*/([^/]*?)(\.[^/.]+)?$', '\1');
  RETURN v_file_name;

END;
$_$;