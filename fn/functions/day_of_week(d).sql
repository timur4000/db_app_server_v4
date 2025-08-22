CREATE FUNCTION fn.day_of_week(v_date date) RETURNS integer
    LANGUAGE plpgsql
    AS $$

---- DECLARE   v_day_of_week INTEGER := EXTRACT(DOW FROM v_date);

BEGIN

  /*
  
  Понедельник --> 1
  Вторник     --> 2
  Среда       --> 3
  Четверг     --> 4
  Пятница     --> 5
  Суббота     --> 6
  Воскресенье --> 7
    
  */

  /*
  IF (v_day_of_week = 0)
    THEN
      v_day_of_week = 7;
  END IF;
  RETURN (v_day_of_week);
  */

  RETURN extract(isodow from v_date);

END;
$$;