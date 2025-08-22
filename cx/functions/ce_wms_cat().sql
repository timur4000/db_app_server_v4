CREATE FUNCTION cx.ce_wms_cat() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms_cat'; END; $$;