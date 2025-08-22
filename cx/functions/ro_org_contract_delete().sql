CREATE FUNCTION cx.ro_org_contract_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_contract_delete'::TEXT); END; $$;