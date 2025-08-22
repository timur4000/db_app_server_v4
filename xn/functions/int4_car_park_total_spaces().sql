CREATE FUNCTION xn.int4_car_park_total_spaces() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('CAR_PARK_TOTAL_NUMBER_OF_PARKING_SPACES', null); END; $$;