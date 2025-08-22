CREATE FUNCTION cx.ro_org_contract_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_contract_update'::TEXT); END; $$;