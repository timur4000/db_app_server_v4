CREATE FUNCTION xm.f_check_server_timezone() RETURNS text
    LANGUAGE plpgsql
    AS $$

DECLARE
  v_result TEXT := '';

BEGIN



  IF (fn.server_timezone_hour() != xn.int4_sys_server_timezone())
    THEN


      v_result :=
      'Current timezone = ' || current_setting('TIMEZONE') || ' (' || fn.server_timezone_hour() :: TEXT || ')' ||
      '; The value that should be = ' || xn.text_sys_server_timezone() || ' (' || xn.int4_sys_server_timezone() :: TEXT || ')';


  END IF;



  RETURN (v_result);


END;
$$;