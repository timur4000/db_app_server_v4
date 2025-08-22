CREATE FUNCTION ro.code_s_deputy() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('s_deputy'::TEXT); END; $$;