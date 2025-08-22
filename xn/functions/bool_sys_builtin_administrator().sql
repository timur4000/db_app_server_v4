CREATE FUNCTION xn.bool_sys_builtin_administrator() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_BUILTIN_ADMINISTRATOR', null); END; $$;