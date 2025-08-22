CREATE FUNCTION xn.bool_lib_allow_delete_book_having_copies() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('LIB_ALLOW_DELETE_BOOK_HAVING_COPIES', null); END; $$;