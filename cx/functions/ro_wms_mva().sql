CREATE FUNCTION cx.ro_wms_mva() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mva'::TEXT); END; $$;