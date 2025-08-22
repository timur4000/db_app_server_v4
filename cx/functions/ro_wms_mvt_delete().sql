CREATE FUNCTION cx.ro_wms_mvt_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvt_delete'::TEXT); END; $$;