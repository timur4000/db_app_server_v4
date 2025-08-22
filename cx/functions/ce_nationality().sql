CREATE FUNCTION cx.ce_nationality() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'nationality'; END; $$;