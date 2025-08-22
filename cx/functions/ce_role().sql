CREATE FUNCTION cx.ce_role() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'role'; END; $$;