CREATE FUNCTION ro.code_lib_access_denied() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('lib_access_denied'::TEXT); END; $$;