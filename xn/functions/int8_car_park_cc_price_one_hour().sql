CREATE FUNCTION xn.int8_car_park_cc_price_one_hour() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('CAR_PARK_COST_OF_ONE_HOUR_IN_CONVENTIONAL_CURRENCY', null); END; $$;