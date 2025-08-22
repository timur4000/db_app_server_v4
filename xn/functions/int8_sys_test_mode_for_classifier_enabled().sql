CREATE FUNCTION xn.int8_sys_test_mode_for_classifier_enabled() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_TEST_MODE_FOR_CLASSIFIER_ENABLED', null); END; $$;