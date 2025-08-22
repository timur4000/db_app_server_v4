CREATE FUNCTION xn.int8_sys_password_hash_length_of_string() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_PASSWORD_HASH_LENGTH_OF_STRING', null); END; $$;