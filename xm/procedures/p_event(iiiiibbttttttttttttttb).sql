CREATE PROCEDURE xm.p_event(IN v_id_person integer, IN v_id_lang integer, IN v_id_msg integer, IN v_id_log_level integer, IN v_id_entity integer, IN v_id_object bigint, IN v_id_reg bigint, IN v_code_entity text, IN v_code_object text, IN v_code_lang text, IN v_name_object text, IN v_desc_object text, IN v_prop_object text, IN v_text_event text, IN v_note_event text, IN v_code_request text, IN v_request text, IN v_module text, IN v_state text, IN v_exc text, IN v_table text, INOUT v_id_event bigint DEFAULT 0)
    LANGUAGE plpgsql
    AS $$ DECLARE

    x_login            TEXT      := ''::TEXT;  
    x_empty            TEXT      := ''::TEXT;
    
    d_current          TIMESTAMP := CURRENT_TIMESTAMP;  
    x_code_request     TEXT      := TRIM(COALESCE(v_code_request, x_empty));
    
    x_id_resp          INT4;
    x_id_object        INT8;
    x_id_entity        INT8; 
    x_id_person        INT4;  
    x_id_person_event  INT4      := 0;
  
BEGIN

    v_id_reg            := fn.non_negative(v_id_reg      );
    v_id_msg            := fn.non_negative(v_id_msg      );
    v_id_lang           := fn.non_negative(v_id_lang     );
    v_id_person         := fn.non_negative(v_id_person   );
    v_id_object         := fn.non_negative(v_id_object   );
    v_id_entity         := fn.non_negative(v_id_entity   );
    v_id_log_level      := fn.non_negative(v_id_log_level);
      
    v_code_entity       := fx.not_null(v_code_entity  );
    v_code_object       := fx.not_null(v_code_object  );
    v_name_object       := fx.not_null(v_name_object  );
    v_desc_object       := fx.not_null(v_desc_object  );
    v_prop_object       := fx.not_null(v_prop_object  );
    v_text_event        := fx.not_null(v_text_event   );
    v_note_event        := fx.not_null(v_note_event   );
    v_code_request      := fx.not_null(v_code_request );
    v_code_lang         := fx.not_null(v_code_lang    );
    
    v_request           := fx.not_null( v_request     );
    v_module            := fx.not_null( v_module      );
    v_state             := fx.not_null( v_state       );
    v_exc               := fx.not_null( v_exc         );
    v_table             := fx.not_null( v_table       );

    v_id_lang           := xm.f_get_id_lang(v_id_lang, v_code_lang);
    
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------     
 
    IF v_id_reg > 0 THEN ---- По ID REG попробуем определить ID OBJECT and ID ENTITY ----
       SELECT id_object, id_entity INTO x_id_object, x_id_entity FROM xm.a_reg WHERE id_reg = v_id_reg;
       IF x_id_object > 0 AND x_id_entity > 0 THEN
          v_id_object = x_id_object; v_id_entity = x_id_entity;
       END IF;
    ELSE  ---- По ID OBJECT and ID ENTITY попробуем определить ID REG ----
      IF v_id_entity > 0 AND v_id_object > 0 THEN
         SELECT id_reg INTO v_id_reg FROM xm.a_reg WHERE id_object = v_id_object AND id_entity = v_id_entity;
         v_id_reg := fn.not_null(v_id_reg);
      END IF;
    END IF;

    SELECT id_person, id_resp, f_login INTO x_id_person, x_id_resp, x_login FROM xm.h_person WHERE id_person > 0 AND id_person = v_id_person;

    x_id_resp   := COALESCE ( x_id_resp,   0   );
    x_id_person := COALESCE ( x_id_person, 0   );
    x_login     := fx.not_null(x_login);
    
    IF  x_id_person < 1  THEN
        v_id_person := 0;
    END IF;
    
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        
    IF (x_code_request = x_empty) AND v_request LIKE '{%"IdRequest"%}' THEN
        x_code_request := xm.f_json_string_trim('IdRequest', x_empty, v_request);
    END IF;
    
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------     

    CALL xm.procedure_save_person_name_for_event_log
    (
        vi_person       := x_id_person,
        vi_resp         := x_id_resp,
        vx_login        := x_login,
        vi_person_event := x_id_person_event ---- OUTPUT ----
    );

    IF x_id_person_event < 1 THEN
      RAISE EXCEPTION 'Procedure [xm.p_event] reports error: Variable [x_id_person_event] has incorrect value = %', x_id_person_event
        USING HINT = 'Please check if the procedure [xm.procedure_save_person_name_for_event_log] works correctly';
    END IF;
 
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------     
  
    v_id_msg := COALESCE(v_id_msg, 0);

    IF v_id_msg < 0 THEN v_id_msg := 60001; END IF;

    IF length(trim(v_exc)) < 2 then
        v_exc = x_empty;
    end if;
        
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------     
         
    v_id_log_level = ABS( v_id_log_level );

    IF v_id_log_level > 0 THEN
       IF NOT EXISTS(select * from xc.c_log_level where id_object = v_id_log_level) THEN
          v_id_log_level := 0;
       END IF;
    END IF;
   
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------   
   
    IF v_id_entity <= 0 AND v_code_entity != x_empty THEN
       SELECT id_entity INTO v_id_entity FROM xm.a_entity WHERE f_code ILIKE v_code_entity LIMIT 1;
       v_id_entity := COALESCE(v_id_entity,  0);
    END IF;
   
    ------------------------------------------------------------------------------------------------------------------------------------------------------------------------   
    
    BEGIN

        INSERT INTO xm.h_event   
        (
        d_event,     
        id_msg,     
        id_person_event,   
        id_log_level, 
        id_entity,
        id_reg,
        id_object,
        
        code_object,
        code_request,    
          
        n_object,        
        n_descr,         
        n_prop,          
        n_event,         
        n_note,          
          
        n_module,      
        n_request,   
        n_state,     
        n_exc,         
        n_table     
        )
        
        VALUES
        
        (
        d_current, 
        v_id_msg,   
        x_id_person_event,   
        v_id_log_level,
        v_id_entity,
        v_id_reg,
        v_id_object,
        
        v_code_object,
        x_code_request,
    
        v_name_object,
        v_desc_object,
        v_prop_object,
        v_text_event,
        v_note_event,
    
        v_module,     
        v_request,   
        v_state, 
        v_exc,   
        v_table   
        )
        
        RETURNING id_event INTO v_id_event;

    EXCEPTION  WHEN OTHERS THEN NULL;

    END;


END; $$;