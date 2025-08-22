CREATE FUNCTION ro.code_lib_chief() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('lib_chief'::TEXT); END; $$;