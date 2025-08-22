CREATE FUNCTION xn.bool_wms_asset_separable_int() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_ASSET_SEPARABLE_INTEGER', null); END; $$;