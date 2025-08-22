CREATE FUNCTION ro.code_lib_librarian() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('lib_librarian'::TEXT); END; $$;