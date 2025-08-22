CREATE FUNCTION cx.ro_rb_update_id() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update_id'::TEXT); END; $$;