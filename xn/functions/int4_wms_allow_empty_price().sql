CREATE FUNCTION xn.int4_wms_allow_empty_price() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_ALLOW_EMPTY_PRICE', null); END; $$;