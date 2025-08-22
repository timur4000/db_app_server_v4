CREATE FUNCTION cx.ce_marriage() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'marriage'; END; $$;