CREATE FUNCTION fb.time_intersection(a timestamp without time zone, b timestamp without time zone, x timestamp without time zone, y timestamp without time zone) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE

  /* Функция вернёт значение TRUE если два периода времени имеют непустое пересечение */

  result BOOLEAN := FALSE;
  temp TIMESTAMP(3);

  k1 TIMESTAMP(3);
  k2 TIMESTAMP(3);

  m1 TIMESTAMP(3);
  m2 TIMESTAMP(3);

---- Предполагается что отрезок [k1; k2] расположен раньше чем отрезок [m1; m2] то есть k1 <= m1

BEGIN

  IF (a > b)
    THEN
      temp := a;
      a := b;
      b := temp;
  END IF;

  IF (x > y)
    THEN
      temp := x;
      x := y;
      y := temp;
  END IF;

  IF (a = b) OR (x = y)
    THEN
      RETURN result;
  END IF;


  IF (a <= x)
    THEN
      k1 := a;
      k2 := b;
      m1 := x;
      m2 := y;
    ELSE
      k1 := x;
      k2 := y;
      m1 := a;
      m2 := b;
  END IF;


  a := k1;
  b := k2;
  x := m1;
  y := m2;

  ----  к этому моменту мы знаем что  a <= x ----

  IF (b <= x)
    THEN
      RETURN result;
  END IF;


  result := TRUE;

  RETURN result;

END;

$$;