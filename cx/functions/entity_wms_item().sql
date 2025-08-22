CREATE FUNCTION cx.entity_wms_item() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms_item'; END; $$;