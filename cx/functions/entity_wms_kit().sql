CREATE FUNCTION cx.entity_wms_kit() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms_kit_instance'; END; $$;