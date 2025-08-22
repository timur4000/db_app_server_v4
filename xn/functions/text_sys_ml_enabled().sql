CREATE FUNCTION xn.text_sys_ml_enabled() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_MULTILANGUAGE_ENABLED', null); END; $$;