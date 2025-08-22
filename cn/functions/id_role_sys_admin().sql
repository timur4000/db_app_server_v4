CREATE FUNCTION cn.id_role_sys_admin() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 2;
END;
$$;