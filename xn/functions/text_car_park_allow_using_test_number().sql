CREATE FUNCTION xn.text_car_park_allow_using_test_number() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('CAR_PARK_ALLOW_USING_TEST_CAR_NUMBER', null); END; $$;