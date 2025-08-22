CREATE FUNCTION xn.bool_lib_book_rental_duration_minutes() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('LIB_BOOK_RENTAL_DURATION_MINUTES', null); END; $$;