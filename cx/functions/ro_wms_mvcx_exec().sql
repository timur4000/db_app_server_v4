CREATE FUNCTION cx.ro_wms_mvcx_exec() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvcx_exec'::TEXT); END; $$;