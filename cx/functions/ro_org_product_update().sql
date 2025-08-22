CREATE FUNCTION cx.ro_org_product_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_product_update'::TEXT); END; $$;