CREATE FUNCTION xn.bool_sys_database_name() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_DATABASE_NAME', null); END; $$;