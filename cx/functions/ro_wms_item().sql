CREATE FUNCTION cx.ro_wms_item() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item'::TEXT); END; $$;