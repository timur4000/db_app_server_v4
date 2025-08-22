CREATE FUNCTION cx.ce_food() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'food'; END; $$;