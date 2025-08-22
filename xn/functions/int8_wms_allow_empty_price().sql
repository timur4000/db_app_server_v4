CREATE FUNCTION xn.int8_wms_allow_empty_price() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_ALLOW_EMPTY_PRICE', null); END; $$;