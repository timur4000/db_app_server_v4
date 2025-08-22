CREATE FUNCTION cx.ce_ledger() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'ledger'; END; $$;