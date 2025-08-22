CREATE FUNCTION cx.ro_org_consignment_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_consignment_delete'::TEXT); END; $$;