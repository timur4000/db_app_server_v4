CREATE FUNCTION ro.code_cp_manager() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('cp_manager'::TEXT); END; $$;