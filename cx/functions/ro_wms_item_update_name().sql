CREATE FUNCTION cx.ro_wms_item_update_name() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_name'::TEXT); END; $$;