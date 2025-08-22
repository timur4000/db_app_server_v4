CREATE FUNCTION fn.first_non_zero(v_n1 integer, v_n2 integer DEFAULT 0, v_n3 integer DEFAULT 0, v_n4 integer DEFAULT 0, v_n5 integer DEFAULT 0) RETURNS integer
    LANGUAGE plpgsql
    AS $$

BEGIN

  if (coalesce(v_n1, 0) != 0) then RETURN  v_n1; END if;
  if (coalesce(v_n2, 0) != 0) then RETURN  v_n2; END if;
  if (coalesce(v_n3, 0) != 0) then RETURN  v_n3; END if;
  if (coalesce(v_n4, 0) != 0) then RETURN  v_n4; END if;
  if (coalesce(v_n5, 0) != 0) then RETURN  v_n5; END if;

  RETURN 0;
  
END;
$$;