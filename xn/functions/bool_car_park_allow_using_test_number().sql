CREATE FUNCTION xn.bool_car_park_allow_using_test_number() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('CAR_PARK_ALLOW_USING_TEST_CAR_NUMBER', null); END; $$;