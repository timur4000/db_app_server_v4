CREATE FUNCTION xn.text_sys_builtin_administrator() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_BUILTIN_ADMINISTRATOR', null); END; $$;