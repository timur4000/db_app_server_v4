CREATE PROCEDURE xm.p_user_check(INOUT i_user integer, IN v_key text, IN v_req text, INOUT v_lang text, INOUT i_lang integer, INOUT o_error integer, INOUT o_res text, INOUT b_check boolean)
    LANGUAGE plpgsql
    AS $$ 
DECLARE 

 x_empty TEXT := ''::TEXT;

BEGIN  ---- Данная процедура должна вызываться в начале каждой процедуры сервера (прежде всего в процедурах типа "inner") ----

  o_error  := 0;

  i_user   := COALESCE ( i_user, 0       );
  v_key    := COALESCE ( v_key,  x_empty );
  i_user   := xm.f_get_id_person (i_user, v_key );
  b_check  := ( i_user > 0 );
  
  IF ( b_check = FALSE ) THEN

    o_error := 60005;

  ELSE

    i_lang  := xm.f_get_id_lang   (i_lang, v_lang );  ---- o_res := xm.f_return_code(o_error); ----
    v_lang  := xm.f_get_code_lang (i_lang, x_empty);
    
  RETURN; END IF;



  
  o_res     := xm.f_return_code(o_error, 0,  0, x_empty, x_empty, v_req);

END; $$;