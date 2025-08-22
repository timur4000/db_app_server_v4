CREATE FUNCTION xn.int8_sys_reg_device_inventory() RETURNS bigint
    LANGUAGE plpgsql
    AS $$ BEGIN RETURN xn.f_get_int8_value('S_REGISTRATION_INVENTORY', null); END; $$;