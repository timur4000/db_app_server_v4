CREATE FUNCTION cx.ro_org_product_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_product_delete'::TEXT); END; $$;