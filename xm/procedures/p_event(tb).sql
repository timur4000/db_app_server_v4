CREATE PROCEDURE xm.p_event(IN v_json text, INOUT v_id_event bigint DEFAULT 0)
    LANGUAGE plpgsql
    AS $$ DECLARE

  v_id_person        INTEGER; 
  v_id_lang          INTEGER;
  
  v_id_msg           INTEGER; 
  v_id_log_level     INTEGER; 
  
  v_id_entity        INTEGER; 
  
  x_id_event         BIGINT;
  v_id_object        BIGINT; 
  v_id_reg           BIGINT;
  
  v_code_entity      TEXT; 
  v_code_object      TEXT; 
  v_code_lang        TEXT;
  
  v_name_object      TEXT; 
  v_desc_object      TEXT; 
  v_prop_object      TEXT; 
  
  v_text_event       TEXT; 
  v_note_event       TEXT; 
  
  v_code_request     TEXT; 
  v_request          TEXT;
   
  v_module           TEXT;
  v_state            TEXT; 
  v_exc              TEXT; 
  v_table            TEXT; 
  x_empty            TEXT := '';

BEGIN

    v_id_person         := xm.f_json_nn_int4 ('IdPerson',    v_json);
    v_id_msg            := xm.f_json_nn_int4 ('IdMessage',   v_json);
    v_id_lang           := xm.f_json_nn_int4 ('IdLanguage',  v_json);
    v_id_log_level      := xm.f_json_nn_int4 ('IdLogLevel',  v_json);  
    v_id_object         := xm.f_json_nn_int8 ('IdObject',    v_json);
    v_id_entity         := xm.f_json_nn_int4 ('IdEntity',    v_json);
    v_id_reg            := xm.f_json_nn_int8 ('IdReg',       v_json);
    
    v_code_lang         := xm.f_json_text    ('CodeLanguage', v_json);
    v_code_entity       := xm.f_json_text    ('CodeEntity',   v_json); 
    v_code_object       := xm.f_json_text    ('CodeObject',   v_json); 
    v_name_object       := xm.f_json_text    ('NameObject',   v_json); 
    v_desc_object       := xm.f_json_text    ('DescObject',   v_json); 
    v_prop_object       := xm.f_json_text    ('PropObject',   v_json); 
    v_text_event        := xm.f_json_text    ('TextEvent',    v_json); 
    v_note_event        := xm.f_json_text    ('NoteEvent',    v_json); 
    v_code_request      := xm.f_json_text    ('IdRequest',    v_json); 
 
    v_request           := xm.f_json_text    ('TextRequest',  v_json); 
    v_module            := xm.f_json_text    ('TextModule',   v_json); 
    v_state             := xm.f_json_text    ('TextState',    v_json); 
    v_exc               := xm.f_json_text    ('TextExc',      v_json); 
    v_table             := xm.f_json_text    ('TextTable',    v_json);  


    
call xm.p_event
(
v_id_person    => v_id_person,
v_id_lang      => v_id_lang,
v_id_msg       => v_id_msg,
v_id_log_level => v_id_log_level,

v_id_entity    => v_id_entity,
v_id_object    => v_id_object,
v_id_reg       => v_id_reg,

v_code_entity  => v_code_entity,
v_code_object  => v_code_object,
v_code_lang    => v_code_lang,

v_name_object  => v_name_object,
v_desc_object  => v_desc_object,
v_prop_object  => v_prop_object,
v_text_event   => v_text_event,
v_note_event   => v_note_event,
v_code_request => v_code_request,
v_request      => v_request,
v_module       => v_module,
v_state        => v_state,
v_exc          => v_exc,
v_table        => v_table,
v_id_event     => x_id_event ---- This is the OUTPUT parameter ----
);
    

END; $$;