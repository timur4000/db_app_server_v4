CREATE FUNCTION ro.code_s_auditor() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('s_auditor'::TEXT); END; $$;