CREATE FUNCTION xn.int8_car_park_cc_rate() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('CAR_PARK_CONVENTIONAL_CURRENCY_RATE', null); END; $$;