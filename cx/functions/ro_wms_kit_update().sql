CREATE FUNCTION cx.ro_wms_kit_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_kit_update'::TEXT); END; $$;