CREATE PROCEDURE xm.p_list_of_request_types(INOUT o_res text, INOUT o_error integer, IN v_request_type text DEFAULT ''::text)
    LANGUAGE plpgsql
    AS $$
DECLARE ---- Выдача содержимого таблицы a_request_handler ----

 x_msg	    TEXT := '';
 x_exc		  TEXT := '';
 x_req      TEXT := '';
 x_note		  TEXT := '';
 x_data     TEXT := ''; 
 x_table	  TEXT := '';
 x_state    TEXT := '';
 x_empty    TEXT := '';

 x_id_msg   xm.a_message.id_msg%TYPE := 0;
 x_proc		  TEXT := 'p_list_of_request_types';
 x_id_event BIGINT;
  
 d_current  TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

BEGIN
  
 v_request_type := fx.not_null(v_request_type); 
 
 x_data := 
 json_agg(a) FROM

     (

       SELECT DISTINCT

       api_version      AS "ApiVersion",

       type_request     as "TypeRequestName",  

       stored_procedure AS "StoredProcedureName"

       FROM xm.a_request_handler   
      
       WHERE 
         
         ( api_version != x_empty AND api_version != '0' ) 
         
         AND 
         
         ( type_request ilike v_request_type OR v_request_type = x_empty )

       ORDER BY api_version, type_request, stored_procedure

     ) a;

  
 o_error := 0;
 o_res   := xm.f_return_code(o_error, 0, 0,  x_msg, x_note);
 o_res   := xm.f_return_code_add(o_res, x_data, 1, 1, 0, 'StoredProcedure' );  
  
EXCEPTION  WHEN OTHERS THEN  GET STACKED DIAGNOSTICS x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL, x_e3    = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME;  x_exc = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );

 o_error := 60015; 

 CALL xm.p_event
      (
     v_id_person => 0,
     v_id_lang   => 0,
     v_id_msg    => o_error,

     v_id_log_level => cn.log_level_error(),
     v_id_entity    => 0,
     v_id_object    => 0,
     v_id_reg       => 0,

     v_code_entity  => x_empty,
     v_code_object  => x_empty,
     v_code_lang    => x_empty,
     v_name_object  => x_empty,
     v_desc_object  => x_empty,
     v_prop_object  => x_empty,
     v_text_event   => x_msg,
     v_note_event   => 'An error has occurred during stored procedure execution',
     v_code_request => x_empty,

     v_request      => x_empty,
     v_module       => x_proc,

     v_state        => x_state,
     v_exc          => x_exc,
     v_table        => x_table,
     v_id_event     => x_id_event
    );

 o_res   := xm.f_return_code(o_error, 0, x_id_event, x_msg, x_exc);
 
END
$$;