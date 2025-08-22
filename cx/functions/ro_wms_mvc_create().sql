CREATE FUNCTION cx.ro_wms_mvc_create() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvc_create'::TEXT); END; $$;