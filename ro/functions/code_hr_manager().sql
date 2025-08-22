CREATE FUNCTION ro.code_hr_manager() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('hr_manager'::TEXT); END; $$;