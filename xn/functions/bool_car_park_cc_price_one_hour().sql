CREATE FUNCTION xn.bool_car_park_cc_price_one_hour() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('CAR_PARK_COST_OF_ONE_HOUR_IN_CONVENTIONAL_CURRENCY', null); END; $$;