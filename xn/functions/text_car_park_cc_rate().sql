CREATE FUNCTION xn.text_car_park_cc_rate() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('CAR_PARK_CONVENTIONAL_CURRENCY_RATE', null); END; $$;