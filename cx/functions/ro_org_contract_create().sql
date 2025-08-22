CREATE FUNCTION cx.ro_org_contract_create() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_contract_create'::TEXT); END; $$;