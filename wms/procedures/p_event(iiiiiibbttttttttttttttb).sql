CREATE PROCEDURE wms.p_event(IN v_id_location integer, IN v_id_person integer, IN v_id_lang integer, IN v_id_msg integer, IN v_id_log_level integer, IN v_id_entity integer, IN v_id_object bigint, IN v_id_reg bigint, IN v_code_entity text, IN v_code_object text, IN v_code_lang text, IN v_name_object text, IN v_desc_object text, IN v_prop_object text, IN v_text_event text, IN v_note_event text, IN v_code_request text, IN v_request text, IN v_module text, IN v_state text, IN v_exc text, IN v_table text, INOUT v_id_event bigint DEFAULT 0)
    LANGUAGE plpgsql
    AS $$ 

BEGIN

  v_id_location    := fn.non_negative(v_id_location);

  call xm.p_event
  (
  v_id_person    := v_id_person,
  v_id_lang      := v_id_lang,
  v_id_msg       := v_id_msg,
  v_id_log_level := v_id_log_level,

  v_id_entity    := v_id_entity,
  v_id_object    := v_id_object,
  v_id_reg       := v_id_reg,

  v_code_entity  := v_code_entity,
  v_code_object  := v_code_object,
  v_code_lang    := v_code_lang,

  v_name_object  := v_name_object,
  v_desc_object  := v_desc_object,
  v_prop_object  := v_prop_object,
  v_text_event   := v_text_event,
  v_note_event   := v_note_event,

  v_code_request := v_code_request,
  v_request      := v_request,
  v_module       := v_module,
  v_state        := v_state,
  v_exc          := v_exc,
  v_table        := v_table,

  v_id_event     := v_id_event
  );

  IF v_id_location > 0 THEN
  BEGIN
     INSERT INTO wms.h_event ( id_event, id_location ) VALUES ( v_id_event, v_id_location ); 
  EXCEPTION WHEN OTHERS THEN NULL;
  END;
  END IF;

END; $$;