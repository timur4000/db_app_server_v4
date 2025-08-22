CREATE FUNCTION xn.int4_sys_password_hash_length_of_string() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_PASSWORD_HASH_LENGTH_OF_STRING', null); END; $$;