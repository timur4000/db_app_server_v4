CREATE FUNCTION xn.bool_sys_reg_device_movement() RETURNS boolean
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_bool_value('S_REGISTRATION_MOVEMENT', null); END; $$;