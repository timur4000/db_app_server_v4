CREATE FUNCTION cx.ro_wms_mvc_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvc_delete'::TEXT); END; $$;