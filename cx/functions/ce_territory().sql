CREATE FUNCTION cx.ce_territory() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'territory'; END; $$;