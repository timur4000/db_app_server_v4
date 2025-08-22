CREATE FUNCTION xn.int4_sys_test_mode_for_classifier_enabled() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_TEST_MODE_FOR_CLASSIFIER_ENABLED', null); END; $$;