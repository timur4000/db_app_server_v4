CREATE FUNCTION ro.code_hr_registrar() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('hr_registrar'::TEXT); END; $$;