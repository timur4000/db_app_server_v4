CREATE FUNCTION cx.ce_action() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'action'; END; $$;