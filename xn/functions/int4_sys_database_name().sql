CREATE FUNCTION xn.int4_sys_database_name() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_DATABASE_NAME', null); END; $$;