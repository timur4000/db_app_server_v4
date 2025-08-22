CREATE FUNCTION cx.ro_rb_update_name() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update_name'::TEXT); END; $$;