CREATE FUNCTION ro.code_s_admin() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('s_admin'::TEXT); END; $$;