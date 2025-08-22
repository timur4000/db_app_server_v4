CREATE FUNCTION xn.bool_wms_add_postfix() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_ADD_POSTFIX_TO_INV_NUMBER', null); END; $$;