CREATE FUNCTION cx.ce_text() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'text'; END; $$;