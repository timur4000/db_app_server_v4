CREATE FUNCTION cx.ce_unit() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'unit'; END; $$;