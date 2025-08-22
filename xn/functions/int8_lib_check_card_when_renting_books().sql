CREATE FUNCTION xn.int8_lib_check_card_when_renting_books() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('LIB_CHECK_CARD_WHEN_RENTING_BOOKS', null); END; $$;