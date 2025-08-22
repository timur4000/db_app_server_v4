CREATE FUNCTION cx.ro_wms_mvc_crud() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvc_crud'::TEXT); END; $$;