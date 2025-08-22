CREATE FUNCTION ro.code_hr_officer() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('hr_officer'::TEXT); END; $$;