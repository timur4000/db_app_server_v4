CREATE FUNCTION xn.bool_hr_food_card_balance_minimum() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('HR_FOOD_CARD_BALANCE_MINIMUM', null); END; $$;