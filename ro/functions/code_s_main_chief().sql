CREATE FUNCTION ro.code_s_main_chief() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('s_main_chief'::TEXT); END; $$;