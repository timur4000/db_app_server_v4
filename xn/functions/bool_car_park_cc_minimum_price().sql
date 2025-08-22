CREATE FUNCTION xn.bool_car_park_cc_minimum_price() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('CAR_PARK_MINIMUM_COST_IN_CONVENTIONAL_CURRENCY', null); END; $$;