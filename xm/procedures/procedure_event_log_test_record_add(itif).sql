CREATE PROCEDURE xm.procedure_event_log_test_record_add(IN i_invoker integer, IN vx_text text DEFAULT NULL::text, IN i_lang integer DEFAULT 2, IN flag_error boolean DEFAULT false)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg	       TEXT := '';

 x_id_msg      INTEGER := 60000;
 x_id_log      INTEGER := cn.log_level_debug();
 x_id_event    BIGINT  := 0;
 x_exc         TEXT    := '';

BEGIN
  
  IF flag_error THEN 
    x_id_msg := 60001; 
    x_id_log := cn.log_level_error(); 
    x_exc := 'Exception stack trace';
  END IF;

  IF vx_text IS NULL THEN
     vx_text := 'Test event; User request code = ' || fx.random_code ( 16 );
  END IF;

  call xm.p_event
  (
  v_id_person    := i_invoker,
  v_id_lang      := i_lang,
  v_id_msg       := x_id_msg,
  v_id_log_level := x_id_log,

  v_id_entity    := 0,
  v_id_object    := 0,
  v_id_reg       := 0,

  v_code_entity  := null,
  v_code_object  := null,
  v_code_lang    := null,

  v_name_object  := 'Name object',
  v_desc_object  := 'Description',
  v_prop_object  := 'Properties',
  v_text_event   := vx_text,
  v_note_event   := 'Note event',

  v_code_request := 'Code of request = 12345',
  v_request      := 'Request JSON = {"Vasya":12345}',
  v_module       := 'Module Name',
  v_state        := 'STATE',
  v_exc          := x_exc,
  v_table        := 'Name of the table',

  v_id_event     := x_id_event
  );

END;
$$;