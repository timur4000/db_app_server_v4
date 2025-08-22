CREATE PROCEDURE xm.p_get_limit_and_offset(IN v_limit_default integer, INOUT o_limit integer, INOUT o_offset integer, INOUT o_count_only integer)
    LANGUAGE plpgsql
    AS $$

BEGIN

   IF COALESCE(v_limit_default, 0) < 1 then
     v_limit_default := 100000;
   END IF;
   
   o_limit  := fn.non_negative (o_limit  );
   o_offset := fn.non_negative (o_offset );
       
   if (o_limit = 0) then
     o_limit := v_limit_default;
   END IF;

   o_count_only := CASE WHEN (o_count_only = 0) THEN 0 ELSE 1 END;

END;
$$;