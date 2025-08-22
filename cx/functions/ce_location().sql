CREATE FUNCTION cx.ce_location() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'location'; END; $$;