CREATE FUNCTION cx.ce_lit_form() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'lit_form'; END; $$;