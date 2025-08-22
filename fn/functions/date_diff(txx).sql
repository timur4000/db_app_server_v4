CREATE FUNCTION fn.date_diff(v_unit_of_time text, v_start_time timestamp without time zone, v_end_time timestamp without time zone) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
  diff_interval INTERVAL;
  diff BIGINT = 0;
  years_diff BIGINT = 0;
BEGIN
  IF v_unit_of_time IN ('yy', 'yyyy', 'year', 'mm', 'm', 'month')
    THEN
      years_diff = DATE_PART('year', v_end_time) - DATE_PART('year', v_start_time);

      IF v_unit_of_time IN ('yy', 'yyyy', 'year')
        THEN
          -- SQL Server does not count full years passed (only difference between year parts)
          RETURN ABS(years_diff);
        ELSE
          -- If end month is less than start month it will subtracted
          RETURN ABS(years_diff * 12 + (DATE_PART('month', v_end_time) - DATE_PART('month', v_start_time)));
      END IF;
  END IF;

  -- Minus operator returns interval 'DDD days HH:MI:SS'  
  diff_interval = v_end_time - v_start_time;

  diff = diff + DATE_PART('day', diff_interval);

  IF v_unit_of_time IN ('wk', 'ww', 'week')
    THEN
      diff = diff / 7;
      RETURN ABS(diff);
  END IF;

  IF v_unit_of_time IN ('dd', 'd', 'day')
    THEN
      RETURN ABS(diff);
  END IF;

  diff = diff * 24 + DATE_PART('hour', diff_interval);

  IF v_unit_of_time IN ('hh', 'hour')
    THEN
      RETURN ABS(diff);
  END IF;

  diff = diff * 60 + DATE_PART('minute', diff_interval);

  IF v_unit_of_time IN ('mi', 'n', 'minute')
    THEN
      RETURN ABS(diff);
  END IF;

  diff = diff * 60 + DATE_PART('second', diff_interval);

  RETURN ABS(diff);
END;
$$;