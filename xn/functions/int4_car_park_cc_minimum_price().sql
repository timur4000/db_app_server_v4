CREATE FUNCTION xn.int4_car_park_cc_minimum_price() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('CAR_PARK_MINIMUM_COST_IN_CONVENTIONAL_CURRENCY', null); END; $$;