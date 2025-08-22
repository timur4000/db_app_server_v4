CREATE FUNCTION cx.ro_wms_mvcx_cancel() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvcx_cancel'::TEXT); END; $$;