CREATE FUNCTION xn.int8_sys_database_name() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_DATABASE_NAME', null); END; $$;