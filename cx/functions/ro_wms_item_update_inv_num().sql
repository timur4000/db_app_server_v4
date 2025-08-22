CREATE FUNCTION cx.ro_wms_item_update_inv_num() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_inv_num'::TEXT); END; $$;