CREATE FUNCTION cx.ro_wms_item_update_set_person() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_item_update_set_person'::TEXT); END; $$;