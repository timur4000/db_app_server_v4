CREATE FUNCTION xm.f_message_for_return_code(o_list text, vi_count integer) RETURNS text
    LANGUAGE plpgsql
    AS $$  
begin  

IF 

( 

( o_list IS NULL OR o_list = cx.empty_json_collection() ) 
AND 
( vi_count < 1 ) 

)

THEN
  RETURN 'No data found';
ELSE
  RETURN 'Data provided in response to your request';
end if;

end;
$$;