CREATE FUNCTION fd.time_without_tz(v_time timestamp with time zone) RETURNS timestamp without time zone
    LANGUAGE plpgsql
    AS $$
BEGIN
  ---- Переводим время  TIMESTAMP WITH TIME ZONE в TIMESTAMP WITHOUT TIME ZONE используя TIME ZONE указанную в параметрах БД ----
  RETURN ( v_time AT TIME ZONE xn.text_sys_server_timezone() );
END;
$$;