CREATE FUNCTION cx.entity_wms_contract() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms_contract'; END; $$;