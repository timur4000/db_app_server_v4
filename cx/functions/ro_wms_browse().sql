CREATE FUNCTION cx.ro_wms_browse() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_browse'::TEXT); END; $$;