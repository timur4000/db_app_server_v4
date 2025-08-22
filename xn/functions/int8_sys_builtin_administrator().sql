CREATE FUNCTION xn.int8_sys_builtin_administrator() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_BUILTIN_ADMINISTRATOR', null); END; $$;