CREATE FUNCTION cx.ce_lit_genre() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'lit_genre'; END; $$;