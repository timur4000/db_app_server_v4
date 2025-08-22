CREATE FUNCTION ro.code_hr_chief() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('hr_chief'::TEXT); END; $$;