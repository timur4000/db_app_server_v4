CREATE FUNCTION xn.bool_wms_default_asset() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_DEFAULT_ASSET', null); END; $$;