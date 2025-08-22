CREATE FUNCTION cx.ce_lit_period() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'lit_period'; END; $$;