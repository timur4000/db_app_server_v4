CREATE FUNCTION cx.ro_wms_mvax_remove_from_list() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvax_remove_from_list'::TEXT); END; $$;