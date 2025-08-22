CREATE FUNCTION cx.ro_org_product() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_product'::TEXT); END; $$;