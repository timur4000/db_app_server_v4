CREATE FUNCTION cx.ro_wms_mvcx_add_to_list() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvcx_add_to_list'::TEXT); END; $$;