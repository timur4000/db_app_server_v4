CREATE FUNCTION cx.ro_wms_mva_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mva_update'::TEXT); END; $$;