CREATE FUNCTION xn.text_wms_asset_separable_int() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_ASSET_SEPARABLE_INTEGER', null); END; $$;