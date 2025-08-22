CREATE FUNCTION xn.int4_sys_ml_enabled() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_MULTILANGUAGE_ENABLED', null); END; $$;