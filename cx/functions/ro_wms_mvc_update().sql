CREATE FUNCTION cx.ro_wms_mvc_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvc_update'::TEXT); END; $$;