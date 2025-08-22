CREATE FUNCTION xn.int4_lib_allow_delete_book_having_copies() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('LIB_ALLOW_DELETE_BOOK_HAVING_COPIES', null); END; $$;