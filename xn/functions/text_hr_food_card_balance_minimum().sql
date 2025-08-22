CREATE FUNCTION xn.text_hr_food_card_balance_minimum() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('HR_FOOD_CARD_BALANCE_MINIMUM', null); END; $$;