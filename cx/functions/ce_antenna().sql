CREATE FUNCTION cx.ce_antenna() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'antenna'; END; $$;