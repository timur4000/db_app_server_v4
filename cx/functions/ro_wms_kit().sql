CREATE FUNCTION cx.ro_wms_kit() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_kit'::TEXT); END; $$;