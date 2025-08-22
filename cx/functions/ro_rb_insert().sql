CREATE FUNCTION cx.ro_rb_insert() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_insert'::TEXT); END; $$;