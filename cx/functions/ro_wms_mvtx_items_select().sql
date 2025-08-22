CREATE FUNCTION cx.ro_wms_mvtx_items_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvtx_items_select'::TEXT); END; $$;