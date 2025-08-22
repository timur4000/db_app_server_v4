CREATE FUNCTION xn.text_sys_password_hash_length_of_string() RETURNS text
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_text_value('S_PASSWORD_HASH_LENGTH_OF_STRING', null); END; $$;