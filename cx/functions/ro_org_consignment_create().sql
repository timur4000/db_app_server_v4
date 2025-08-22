CREATE FUNCTION cx.ro_org_consignment_create() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_consignment_create'::TEXT); END; $$;