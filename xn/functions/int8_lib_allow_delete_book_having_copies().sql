CREATE FUNCTION xn.int8_lib_allow_delete_book_having_copies() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('LIB_ALLOW_DELETE_BOOK_HAVING_COPIES', null); END; $$;