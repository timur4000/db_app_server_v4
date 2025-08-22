CREATE FUNCTION cx.ro_wms_item_update_note() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_note'::TEXT); END; $$;