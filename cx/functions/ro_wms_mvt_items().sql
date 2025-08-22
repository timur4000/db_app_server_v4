CREATE FUNCTION cx.ro_wms_mvt_items() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvt_items'::TEXT); END; $$;