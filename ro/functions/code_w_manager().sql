CREATE FUNCTION ro.code_w_manager() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('w_manager'::TEXT); END; $$;