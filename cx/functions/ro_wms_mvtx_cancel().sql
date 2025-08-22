CREATE FUNCTION cx.ro_wms_mvtx_cancel() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvtx_cancel'::TEXT); END; $$;