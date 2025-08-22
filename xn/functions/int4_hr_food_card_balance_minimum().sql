CREATE FUNCTION xn.int4_hr_food_card_balance_minimum() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('HR_FOOD_CARD_BALANCE_MINIMUM', null); END; $$;