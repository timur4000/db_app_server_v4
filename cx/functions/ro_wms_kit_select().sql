CREATE FUNCTION cx.ro_wms_kit_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_kit_select'::TEXT); END; $$;