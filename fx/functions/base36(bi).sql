CREATE FUNCTION fx.base36(digits bigint, min_width integer DEFAULT 0) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE

  chars CHAR [];
  ret VARCHAR;
  val BIGINT;

BEGIN

  chars := ARRAY['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'];
  val := digits;
  ret := '';
  IF val < 0
    THEN
      val := val * -1;
  END IF;
  WHILE
  val != 0
  LOOP
  ret := chars[(val % 36) + 1] || ret;
  val := val / 36;
  END LOOP;

  IF min_width > 0 AND char_length(ret) < min_width
    THEN
      ret := lpad(ret, min_width, '0');
  END IF;

  RETURN ret;

END;
$$;