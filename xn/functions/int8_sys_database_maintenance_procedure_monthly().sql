CREATE FUNCTION xn.int8_sys_database_maintenance_procedure_monthly() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_DATABASE_MAINTENANCE_PROCEDURE_MONTHLY', null); END; $$;