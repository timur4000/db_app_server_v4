CREATE FUNCTION xn.int8_car_park_total_spaces() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('CAR_PARK_TOTAL_NUMBER_OF_PARKING_SPACES', null); END; $$;