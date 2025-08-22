CREATE FUNCTION fn.sys_id_role_admin() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 2;
END;
$$;