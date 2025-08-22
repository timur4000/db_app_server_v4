CREATE FUNCTION xn.int4_sys_test_mode_for_classifier_prefix_for_object_name() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_TEST_MODE_FOR_CLASSIFIER_PREFIX_FOR_OBJECT_NAME', null); END; $$;