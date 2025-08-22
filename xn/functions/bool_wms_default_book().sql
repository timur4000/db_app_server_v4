CREATE FUNCTION xn.bool_wms_default_book() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_DEFAULT_BOOK', null); END; $$;