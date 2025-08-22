CREATE FUNCTION xn.bool_sys_database_maintenance_procedure_monthly() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_DATABASE_MAINTENANCE_PROCEDURE_MONTHLY', null); END; $$;