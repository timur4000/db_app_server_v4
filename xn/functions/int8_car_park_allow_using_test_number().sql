CREATE FUNCTION xn.int8_car_park_allow_using_test_number() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('CAR_PARK_ALLOW_USING_TEST_CAR_NUMBER', null); END; $$;