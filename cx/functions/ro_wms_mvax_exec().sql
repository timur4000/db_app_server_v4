CREATE FUNCTION cx.ro_wms_mvax_exec() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvax_exec'::TEXT); END; $$;