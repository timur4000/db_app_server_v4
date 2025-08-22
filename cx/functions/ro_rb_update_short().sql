CREATE FUNCTION cx.ro_rb_update_short() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update_short'::TEXT); END; $$;