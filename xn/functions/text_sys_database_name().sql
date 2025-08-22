CREATE FUNCTION xn.text_sys_database_name() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_DATABASE_NAME', null); END; $$;