CREATE FUNCTION xn.int8_sys_default_measure_unit() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('WMS_DEFAULT_MEASURE_UNIT', null); END; $$;