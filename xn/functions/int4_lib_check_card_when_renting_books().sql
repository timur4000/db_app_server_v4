CREATE FUNCTION xn.int4_lib_check_card_when_renting_books() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('LIB_CHECK_CARD_WHEN_RENTING_BOOKS', null); END; $$;