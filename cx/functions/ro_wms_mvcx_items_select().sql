CREATE FUNCTION cx.ro_wms_mvcx_items_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvcx_items_select'::TEXT); END; $$;