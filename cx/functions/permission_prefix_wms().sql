CREATE FUNCTION cx.permission_prefix_wms() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms'; END; $$;