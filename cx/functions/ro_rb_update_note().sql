CREATE FUNCTION cx.ro_rb_update_note() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update_note'::TEXT); END; $$;