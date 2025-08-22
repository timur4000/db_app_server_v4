CREATE FUNCTION xn.int4_sys_default_measure_unit() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('WMS_DEFAULT_MEASURE_UNIT', null); END; $$;