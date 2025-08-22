CREATE FUNCTION xn.int4_sys_ml_default_language() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_MULTILANGUAGE_DEFAULT_LANGUAGE', null); END; $$;