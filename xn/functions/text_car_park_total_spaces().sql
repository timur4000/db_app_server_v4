CREATE FUNCTION xn.text_car_park_total_spaces() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('CAR_PARK_TOTAL_NUMBER_OF_PARKING_SPACES', null); END; $$;