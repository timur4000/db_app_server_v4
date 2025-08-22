CREATE FUNCTION xn.bool_car_park_cc_rate() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('CAR_PARK_CONVENTIONAL_CURRENCY_RATE', null); END; $$;