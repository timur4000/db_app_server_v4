CREATE FUNCTION xm.f_print(text) RETURNS void
    LANGUAGE plpgsql
    AS $_$ begin raise notice '%', $1; end $_$;