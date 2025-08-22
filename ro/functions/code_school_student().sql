CREATE FUNCTION ro.code_school_student() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('school_student'::TEXT); END; $$;