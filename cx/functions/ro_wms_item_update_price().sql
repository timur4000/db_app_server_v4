CREATE FUNCTION cx.ro_wms_item_update_price() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_price'::TEXT); END; $$;