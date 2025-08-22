CREATE FUNCTION cx.ro_wms_mvt_create() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvt_create'::TEXT); END; $$;