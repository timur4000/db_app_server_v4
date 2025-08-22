CREATE FUNCTION cx.ro_rb_update() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update'::TEXT); END; $$;