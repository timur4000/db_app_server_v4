CREATE FUNCTION cx.ce_status() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'status'; END; $$;