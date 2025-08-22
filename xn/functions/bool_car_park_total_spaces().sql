CREATE FUNCTION xn.bool_car_park_total_spaces() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('CAR_PARK_TOTAL_NUMBER_OF_PARKING_SPACES', null); END; $$;