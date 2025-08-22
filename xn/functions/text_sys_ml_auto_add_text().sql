CREATE FUNCTION xn.text_sys_ml_auto_add_text() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_MULTILANGUAGE_AUTO_ADD_TEXT', null); END; $$;