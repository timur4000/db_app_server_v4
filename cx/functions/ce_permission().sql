CREATE FUNCTION cx.ce_permission() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'permission'; END; $$;