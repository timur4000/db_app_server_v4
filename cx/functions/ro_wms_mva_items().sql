CREATE FUNCTION cx.ro_wms_mva_items() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mva_items'::TEXT); END; $$;