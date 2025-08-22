CREATE FUNCTION cx.ro_wms_transfer_minus() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('wms_transfer_minus'::TEXT); END; $$;