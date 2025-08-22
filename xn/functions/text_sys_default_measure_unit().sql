CREATE FUNCTION xn.text_sys_default_measure_unit() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('WMS_DEFAULT_MEASURE_UNIT', null); END; $$;