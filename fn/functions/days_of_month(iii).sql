CREATE FUNCTION fn.days_of_month(v_year integer, v_month integer, v_day integer DEFAULT 1) RETURNS integer
    LANGUAGE plpgsql
    AS $$

------- Количество дней в месяце -------

DECLARE

  v_date DATE;

BEGIN
  
  IF v_month < 1 OR v_month > 12 THEN
     RETURN 0;
  END IF;


  BEGIN
     v_date := MAKE_DATE(v_year,v_month,v_day);
  EXCEPTION WHEN OTHERS THEN 
     v_day := 1;
  END;



  RETURN  

   DATE_PART
   (      
          'days', 

          DATE_TRUNC('month', MAKE_DATE(v_year,v_month,v_day))  + '1 MONTH'::INTERVAL - '1 DAY'::INTERVAL
   );

END;
$$;