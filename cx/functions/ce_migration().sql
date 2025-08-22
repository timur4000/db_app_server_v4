CREATE FUNCTION cx.ce_migration() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'migration'; END; $$;