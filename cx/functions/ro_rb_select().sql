CREATE FUNCTION cx.ro_rb_select() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_select'::TEXT); END; $$;