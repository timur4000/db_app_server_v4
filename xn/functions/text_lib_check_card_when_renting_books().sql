CREATE FUNCTION xn.text_lib_check_card_when_renting_books() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('LIB_CHECK_CARD_WHEN_RENTING_BOOKS', null); END; $$;