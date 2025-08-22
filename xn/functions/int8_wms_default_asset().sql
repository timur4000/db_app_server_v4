CREATE FUNCTION xn.int8_wms_default_asset() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_DEFAULT_ASSET', null); END; $$;