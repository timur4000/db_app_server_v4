CREATE FUNCTION xn.text_sys_antenna_code_outgoing() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_ANTENNA_CODE_OUTGOING', null); END; $$;