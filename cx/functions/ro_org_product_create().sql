CREATE FUNCTION cx.ro_org_product_create() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_product_create'::TEXT); END; $$;