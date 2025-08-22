CREATE FUNCTION ro.code_school_director() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('school_director'::TEXT); END; $$;