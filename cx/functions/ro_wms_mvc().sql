CREATE FUNCTION cx.ro_wms_mvc() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvc'::TEXT); END; $$;