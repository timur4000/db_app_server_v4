CREATE FUNCTION cx.ro_rb_update_rank() RETURNS text
    LANGUAGE plpgsql
    AS $$ begin return ('rb_update_rank'::TEXT); END; $$;