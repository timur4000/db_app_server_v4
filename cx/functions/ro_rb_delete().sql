CREATE FUNCTION cx.ro_rb_delete() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_delete'::TEXT); END; $$;