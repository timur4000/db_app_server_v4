CREATE FUNCTION cx.ro_org_contract() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_contract'::TEXT); END; $$;