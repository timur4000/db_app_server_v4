CREATE FUNCTION xn.int8_sys_database_maintenance_procedure_daily() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_DATABASE_MAINTENANCE_PROCEDURE_DAILY', null); END; $$;