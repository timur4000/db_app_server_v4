CREATE FUNCTION xn.int4_wms_add_postfix() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_ADD_POSTFIX_TO_INV_NUMBER', null); END; $$;