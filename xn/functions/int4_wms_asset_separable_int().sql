CREATE FUNCTION xn.int4_wms_asset_separable_int() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_ASSET_SEPARABLE_INTEGER', null); END; $$;