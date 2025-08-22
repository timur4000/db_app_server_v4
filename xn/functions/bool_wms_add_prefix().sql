CREATE FUNCTION xn.bool_wms_add_prefix() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_ADD_PREFIX_TO_INV_NUMBER', null); END; $$;