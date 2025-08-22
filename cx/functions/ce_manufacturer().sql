CREATE FUNCTION cx.ce_manufacturer() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'manufacturer'; END; $$;