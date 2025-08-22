CREATE FUNCTION cx.ce_vehicle() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'vehicle'; END; $$;