CREATE FUNCTION cx.ro_wms_mvcx_remove_from_list() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvcx_remove_from_list'::TEXT); END; $$;