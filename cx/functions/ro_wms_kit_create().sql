CREATE FUNCTION cx.ro_wms_kit_create() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_kit_create'::TEXT); END; $$;