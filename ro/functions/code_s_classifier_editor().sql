CREATE FUNCTION ro.code_s_classifier_editor() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN ('s_classifier_editor'::TEXT); END; $$;