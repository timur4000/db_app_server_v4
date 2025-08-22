CREATE FUNCTION xn.int8_wms_add_postfix() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_ADD_POSTFIX_TO_INV_NUMBER', null); END; $$;