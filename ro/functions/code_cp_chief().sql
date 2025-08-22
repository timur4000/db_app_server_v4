CREATE FUNCTION ro.code_cp_chief() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('cp_chief'::TEXT); END; $$;