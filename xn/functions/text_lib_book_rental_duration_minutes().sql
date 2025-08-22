CREATE FUNCTION xn.text_lib_book_rental_duration_minutes() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('LIB_BOOK_RENTAL_DURATION_MINUTES', null); END; $$;