CREATE FUNCTION cx.ro_wms_item_update_unique_code() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_unique_code'::TEXT); END; $$;