CREATE FUNCTION cx.ro_wms_mvc_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvc_select'::TEXT); END; $$;