CREATE FUNCTION xn.int8_wms_default_type_contract() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_DEFAULT_TYPE_CONTRACT', null); END; $$;