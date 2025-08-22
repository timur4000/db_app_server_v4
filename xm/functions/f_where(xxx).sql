CREATE FUNCTION xm.f_where(v_time timestamp without time zone, v_start timestamp without time zone, v_end timestamp without time zone) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
BEGIN


  RETURN  (  v_time >= v_start AND v_time < v_end  );


END;
$$;