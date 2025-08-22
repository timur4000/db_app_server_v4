CREATE FUNCTION ro.code_lib_client() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('lib_client'::TEXT); END; $$;