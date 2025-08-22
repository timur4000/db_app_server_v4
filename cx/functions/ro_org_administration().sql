CREATE FUNCTION cx.ro_org_administration() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_administration'::TEXT); END; $$;