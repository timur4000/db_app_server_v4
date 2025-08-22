CREATE FUNCTION xn.text_sys_database_maintenance_procedure_daily() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_DATABASE_MAINTENANCE_PROCEDURE_DAILY', null); END; $$;