CREATE FUNCTION xn.int8_sys_ml_default_language() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_MULTILANGUAGE_DEFAULT_LANGUAGE', null); END; $$;