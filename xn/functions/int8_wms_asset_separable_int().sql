CREATE FUNCTION xn.int8_wms_asset_separable_int() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_ASSET_SEPARABLE_INTEGER', null); END; $$;