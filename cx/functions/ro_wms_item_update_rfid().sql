CREATE FUNCTION cx.ro_wms_item_update_rfid() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_rfid'::TEXT); END; $$;