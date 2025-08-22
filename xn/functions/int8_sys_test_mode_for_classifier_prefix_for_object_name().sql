CREATE FUNCTION xn.int8_sys_test_mode_for_classifier_prefix_for_object_name() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_TEST_MODE_FOR_CLASSIFIER_PREFIX_FOR_OBJECT_NAME', null); END; $$;