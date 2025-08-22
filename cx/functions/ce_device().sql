CREATE FUNCTION cx.ce_device() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'device'; END; $$;