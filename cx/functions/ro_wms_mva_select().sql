CREATE FUNCTION cx.ro_wms_mva_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mva_select'::TEXT); END; $$;