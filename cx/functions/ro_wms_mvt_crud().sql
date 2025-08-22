CREATE FUNCTION cx.ro_wms_mvt_crud() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvt_crud'::TEXT); END; $$;