CREATE FUNCTION cx.entity_wms_kit_rule() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms_kit_rule'; END; $$;