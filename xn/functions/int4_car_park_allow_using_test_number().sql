CREATE FUNCTION xn.int4_car_park_allow_using_test_number() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('CAR_PARK_ALLOW_USING_TEST_CAR_NUMBER', null); END; $$;