CREATE FUNCTION xn.text_car_park_cc_price_one_hour() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('CAR_PARK_COST_OF_ONE_HOUR_IN_CONVENTIONAL_CURRENCY', null); END; $$;