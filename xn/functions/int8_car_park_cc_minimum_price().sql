CREATE FUNCTION xn.int8_car_park_cc_minimum_price() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('CAR_PARK_MINIMUM_COST_IN_CONVENTIONAL_CURRENCY', null); END; $$;