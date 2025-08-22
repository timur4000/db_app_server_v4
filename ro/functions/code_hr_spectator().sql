CREATE FUNCTION ro.code_hr_spectator() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('hr_spectator'::TEXT); END; $$;