CREATE FUNCTION cx.ce_country() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'country'; END; $$;