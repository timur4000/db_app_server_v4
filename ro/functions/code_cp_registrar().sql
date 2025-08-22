CREATE FUNCTION ro.code_cp_registrar() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('cp_registrar'::TEXT); END; $$;