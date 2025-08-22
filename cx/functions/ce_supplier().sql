CREATE FUNCTION cx.ce_supplier() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'supplier'; END; $$;