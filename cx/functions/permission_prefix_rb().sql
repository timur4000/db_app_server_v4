CREATE FUNCTION cx.permission_prefix_rb() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN   RETURN 'rb'; END; $$;