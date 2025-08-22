CREATE FUNCTION xn.int8_lib_book_rental_duration_minutes() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('LIB_BOOK_RENTAL_DURATION_MINUTES', null); END; $$;