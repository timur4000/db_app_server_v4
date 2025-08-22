CREATE FUNCTION xn.int4_wms_default_book() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_DEFAULT_BOOK', null); END; $$;