CREATE FUNCTION ro.code_lib_assistant() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('lib_assistant'::TEXT); END; $$;