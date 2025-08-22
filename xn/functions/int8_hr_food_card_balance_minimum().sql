CREATE FUNCTION xn.int8_hr_food_card_balance_minimum() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('HR_FOOD_CARD_BALANCE_MINIMUM', null); END; $$;