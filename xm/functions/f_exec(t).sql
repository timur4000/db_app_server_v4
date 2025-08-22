CREATE FUNCTION xm.f_exec(text) RETURNS SETOF record
    LANGUAGE plpgsql
    AS $_$
BEGIN
  RETURN QUERY EXECUTE $1;
END
$_$;