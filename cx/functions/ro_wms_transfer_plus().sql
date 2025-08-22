CREATE FUNCTION cx.ro_wms_transfer_plus() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_transfer_plus'::TEXT); END; $$;