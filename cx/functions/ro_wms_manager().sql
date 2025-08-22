CREATE FUNCTION cx.ro_wms_manager() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_manager'::TEXT); END; $$;