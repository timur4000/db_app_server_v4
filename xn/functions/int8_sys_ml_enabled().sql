CREATE FUNCTION xn.int8_sys_ml_enabled() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_MULTILANGUAGE_ENABLED', null); END; $$;