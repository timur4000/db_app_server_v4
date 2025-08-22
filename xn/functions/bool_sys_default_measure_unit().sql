CREATE FUNCTION xn.bool_sys_default_measure_unit() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('WMS_DEFAULT_MEASURE_UNIT', null); END; $$;