CREATE FUNCTION xn.text_sys_test_mode_for_classifier_enabled() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_TEST_MODE_FOR_CLASSIFIER_ENABLED', null); END; $$;