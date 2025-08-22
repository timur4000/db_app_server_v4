CREATE FUNCTION xn.int8_wms_add_prefix() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_ADD_PREFIX_TO_INV_NUMBER', null); END; $$;