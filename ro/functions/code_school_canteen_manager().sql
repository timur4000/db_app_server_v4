CREATE FUNCTION ro.code_school_canteen_manager() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('school_canteen_manager'::TEXT); END; $$;