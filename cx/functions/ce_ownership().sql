CREATE FUNCTION cx.ce_ownership() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'ownership'; END; $$;