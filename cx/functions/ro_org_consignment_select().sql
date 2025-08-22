CREATE FUNCTION cx.ro_org_consignment_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_consignment_select'::TEXT); END; $$;