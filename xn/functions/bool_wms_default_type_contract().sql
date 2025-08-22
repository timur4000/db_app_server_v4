CREATE FUNCTION xn.bool_wms_default_type_contract() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_DEFAULT_TYPE_CONTRACT', null); END; $$;