CREATE FUNCTION xn.bool_sys_ml_default_language() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_MULTILANGUAGE_DEFAULT_LANGUAGE', null); END; $$;