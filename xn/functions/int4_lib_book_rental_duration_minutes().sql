CREATE FUNCTION xn.int4_lib_book_rental_duration_minutes() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('LIB_BOOK_RENTAL_DURATION_MINUTES', null); END; $$;