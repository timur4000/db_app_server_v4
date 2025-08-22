CREATE FUNCTION cx.ro_wms_mvax_cancel() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvax_cancel'::TEXT); END; $$;