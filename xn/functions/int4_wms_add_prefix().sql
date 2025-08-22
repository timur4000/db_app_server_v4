CREATE FUNCTION xn.int4_wms_add_prefix() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_ADD_PREFIX_TO_INV_NUMBER', null); END; $$;