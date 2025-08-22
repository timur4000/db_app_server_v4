CREATE FUNCTION cx.ce_invoice() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'invoice'; END; $$;