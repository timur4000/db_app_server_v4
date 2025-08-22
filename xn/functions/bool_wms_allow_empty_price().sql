CREATE FUNCTION xn.bool_wms_allow_empty_price() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_ALLOW_EMPTY_PRICE', null); END; $$;