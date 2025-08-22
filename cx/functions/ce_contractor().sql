CREATE FUNCTION cx.ce_contractor() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'contractor'; END; $$;