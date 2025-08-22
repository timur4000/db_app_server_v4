CREATE FUNCTION cx.ro_wms_mvt_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvt_update'::TEXT); END; $$;