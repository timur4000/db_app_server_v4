CREATE FUNCTION xn.text_sys_ml_default_language() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_MULTILANGUAGE_DEFAULT_LANGUAGE', null); END; $$;