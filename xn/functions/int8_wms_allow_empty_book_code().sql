CREATE FUNCTION xn.int8_wms_allow_empty_book_code() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_ALLOW_EMPTY_BOOK_CODE', null); END; $$;