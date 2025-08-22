CREATE FUNCTION xn.int4_sys_reg_device_movement() RETURNS integer
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int4_value('S_REGISTRATION_MOVEMENT', null); END; $$;