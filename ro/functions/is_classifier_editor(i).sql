CREATE FUNCTION ro.is_classifier_editor(v_id_person integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN  RETURN ( ro.account ( v_id_person, ro.id_s_classifier_editor() ) ); END; $$;