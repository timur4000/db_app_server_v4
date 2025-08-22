CREATE FUNCTION cx.ro_rb_update_parent_id() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update_parent_id'::TEXT); END; $$;