CREATE FUNCTION cx.ce_file() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'file'; END; $$;