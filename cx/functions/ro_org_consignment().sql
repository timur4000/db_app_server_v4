CREATE FUNCTION cx.ro_org_consignment() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_consignment'::TEXT); END; $$;