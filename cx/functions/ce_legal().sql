CREATE FUNCTION cx.ce_legal() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'legal'; END; $$;