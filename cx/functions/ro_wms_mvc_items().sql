CREATE FUNCTION cx.ro_wms_mvc_items() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvc_items'::TEXT); END; $$;