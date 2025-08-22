CREATE FUNCTION ro.code_lib_manager() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('lib_manager'::TEXT); END; $$;