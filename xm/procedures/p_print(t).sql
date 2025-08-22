CREATE PROCEDURE xm.p_print(IN v_message text)
    LANGUAGE plpgsql
    AS $$ 
BEGIN 

  raise notice '%', v_message; 

end 
$$;