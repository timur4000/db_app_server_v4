CREATE FUNCTION xn.bool_sys_password_hash_length_of_string() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_PASSWORD_HASH_LENGTH_OF_STRING', null); END; $$;