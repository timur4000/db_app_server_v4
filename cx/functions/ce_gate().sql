CREATE FUNCTION cx.ce_gate() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'gate'; END; $$;