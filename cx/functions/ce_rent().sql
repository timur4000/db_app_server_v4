CREATE FUNCTION cx.ce_rent() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'rent'; END; $$;