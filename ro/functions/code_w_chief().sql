CREATE FUNCTION ro.code_w_chief() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('w_chief'::TEXT); END; $$;