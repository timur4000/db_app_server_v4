CREATE FUNCTION cx.ro_wms_mva_crud() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mva_crud'::TEXT); END; $$;