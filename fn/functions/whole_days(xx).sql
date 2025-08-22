CREATE FUNCTION fn.whole_days(v_start timestamp without time zone, v_end timestamp without time zone) RETURNS integer
    LANGUAGE plpgsql
    AS $$

/*

Функция считает количество целых календарных дней в указанном интервале времени от date_start до date_end;
Целым календарным считается день, который начался в 00:00:00 и закончился в 00:00:00 (следующего дня);

*/

DECLARE

  x_start TIMESTAMP(3) := date_trunc('day', v_start);
  x_end TIMESTAMP(3) := date_trunc('day', v_end);
  x_result INTEGER := 0;

BEGIN


  IF (v_start > x_start)
    THEN

      x_start := x_start + INTERVAL '1 day'; ---- - INTERVAL '1 millisecond';

  END IF;


  x_result := EXTRACT(DAY FROM x_end - x_start);


  RETURN x_result;

END;
$$;