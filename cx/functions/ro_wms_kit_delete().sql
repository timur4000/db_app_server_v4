CREATE FUNCTION cx.ro_wms_kit_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_kit_delete'::TEXT); END; $$;