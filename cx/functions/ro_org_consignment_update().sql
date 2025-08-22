CREATE FUNCTION cx.ro_org_consignment_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_consignment_update'::TEXT); END; $$;