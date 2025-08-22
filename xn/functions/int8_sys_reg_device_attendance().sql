CREATE FUNCTION xn.int8_sys_reg_device_attendance() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_REGISTRATION_ATTENDANCE', null); END; $$;