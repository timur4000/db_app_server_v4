CREATE FUNCTION cx.ro_wms_mvax_items_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvax_items_select'::TEXT); END; $$;