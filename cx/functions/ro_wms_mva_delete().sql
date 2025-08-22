CREATE FUNCTION cx.ro_wms_mva_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mva_delete'::TEXT); END; $$;