CREATE FUNCTION cx.ce_asset() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'asset'; END; $$;