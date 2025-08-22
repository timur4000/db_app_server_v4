CREATE FUNCTION fx.two_dates_or_one(v_start date, v_end date, v_empty_string boolean DEFAULT false) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF v_empty_string THEN
     RETURN ''::TEXT;
  END IF;


  RETURN

      CASE 
    
          WHEN v_start = v_end
        
          THEN fx.date_to_string(v_start) 
        
          ELSE fx.date_to_string(v_start) || ' - ' || fx.date_to_string(v_end) 
    
      END;

END;
$$;