CREATE FUNCTION xn.int4_wms_default_type_contract() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_DEFAULT_TYPE_CONTRACT', null); END; $$;