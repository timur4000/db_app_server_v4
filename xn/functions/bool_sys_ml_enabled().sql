CREATE FUNCTION xn.bool_sys_ml_enabled() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_MULTILANGUAGE_ENABLED', null); END; $$;