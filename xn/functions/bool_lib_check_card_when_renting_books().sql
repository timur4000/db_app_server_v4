CREATE FUNCTION xn.bool_lib_check_card_when_renting_books() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('LIB_CHECK_CARD_WHEN_RENTING_BOOKS', null); END; $$;