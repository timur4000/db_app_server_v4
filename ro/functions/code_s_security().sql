CREATE FUNCTION ro.code_s_security() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('s_security'::TEXT); END; $$;