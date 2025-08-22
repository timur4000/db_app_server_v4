CREATE FUNCTION cx.ro_wms_mvt_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_mvt_select'::TEXT); END; $$;