CREATE FUNCTION xn.int4_wms_default_asset() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_DEFAULT_ASSET', null); END; $$;