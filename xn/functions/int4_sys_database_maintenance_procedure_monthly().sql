CREATE FUNCTION xn.int4_sys_database_maintenance_procedure_monthly() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_DATABASE_MAINTENANCE_PROCEDURE_MONTHLY', null); END; $$;