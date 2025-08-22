CREATE FUNCTION cx.ro_wms_item_update_barcode() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_barcode'::TEXT); END; $$;