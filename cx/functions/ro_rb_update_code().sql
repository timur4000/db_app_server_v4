CREATE FUNCTION cx.ro_rb_update_code() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update_code'::TEXT); END; $$;