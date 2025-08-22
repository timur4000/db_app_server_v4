CREATE FUNCTION cx.ro_org_product_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('org_product_select'::TEXT); END; $$;