CREATE FUNCTION cx.ro_wms_kit_set_person() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_kit_set_person'::TEXT); END; $$;