CREATE FUNCTION cx.ro_rb_editor() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_editor'::TEXT); END; $$;