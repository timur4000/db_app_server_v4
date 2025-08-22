CREATE FUNCTION cx.ro_wms_mvax_add_to_list() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvax_add_to_list'::TEXT); END; $$;