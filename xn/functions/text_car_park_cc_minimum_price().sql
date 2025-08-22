CREATE FUNCTION xn.text_car_park_cc_minimum_price() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('CAR_PARK_MINIMUM_COST_IN_CONVENTIONAL_CURRENCY', null); END; $$;