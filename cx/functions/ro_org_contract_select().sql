CREATE FUNCTION cx.ro_org_contract_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_contract_select'::TEXT); END; $$;