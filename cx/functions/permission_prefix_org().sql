CREATE FUNCTION cx.permission_prefix_org() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'org'; END; $$;