CREATE FUNCTION cx.ro_wms_mvt() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvt'::TEXT); END; $$;