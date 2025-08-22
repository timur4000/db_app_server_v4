CREATE FUNCTION xn.int4_car_park_cc_rate() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('CAR_PARK_CONVENTIONAL_CURRENCY_RATE', null); END; $$;