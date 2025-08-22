CREATE FUNCTION xn.int4_sys_builtin_administrator() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_BUILTIN_ADMINISTRATOR', null); END; $$;