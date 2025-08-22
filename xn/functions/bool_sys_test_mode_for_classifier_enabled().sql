CREATE FUNCTION xn.bool_sys_test_mode_for_classifier_enabled() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_TEST_MODE_FOR_CLASSIFIER_ENABLED', null); END; $$;