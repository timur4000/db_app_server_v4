CREATE FUNCTION xn.text_lib_allow_delete_book_having_copies() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('LIB_ALLOW_DELETE_BOOK_HAVING_COPIES', null); END; $$;