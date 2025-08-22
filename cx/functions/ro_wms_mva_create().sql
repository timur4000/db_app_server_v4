CREATE FUNCTION cx.ro_wms_mva_create() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mva_create'::TEXT); END; $$;