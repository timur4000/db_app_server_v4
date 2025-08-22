CREATE FUNCTION cx.entity_wms_nomen() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'wms_nomen'; END; $$;