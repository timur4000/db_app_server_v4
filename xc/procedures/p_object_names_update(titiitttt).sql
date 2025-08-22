CREATE PROCEDURE xc.p_object_names_update(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

   x_msg	        TEXT := '';
   x_exc		      TEXT := '';
   x_pak          TEXT := '';
   x_com          TEXT := '';
   x_note		      TEXT := '';
   x_table	      TEXT := '';
   x_state        TEXT := '';
   x_empty        TEXT := '';
  
   x_id_event     BIGINT   := 0;
   b_access       BOOLEAN;
  
   x_proc         TEXT     := 'xc.p_object_names_update'; 
   d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

   x_row_count    INT8;
   x_id_reg       INT8;
   x_id_lang      INT4;
   x_id_object    INT4;
   x_id_entity    INT4;
   x_code_entity  TEXT;
   x_code_lang    TEXT;
   z_old_name     TEXT;

   b_row_exists   BOOLEAN := TRUE; ---- Существует ли вообще строка с названиями на данном языке ----
   b_update_cmd   BOOLEAN := TRUE; ---- Следует ли применить команду UPDATE (если нет то нужно применить INSERT INTO) ----
   
   z_name         TEXT;    z_short        TEXT;    z_note         TEXT;  z_code TEXT;
   b_name         BOOLEAN; b_short        BOOLEAN; b_note         BOOLEAN;

BEGIN  ---- Изменить название одного объекта на одном языке (язык указан в атрибуте RecordLanguage) ----

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

x_id_entity   := xm.f_json_nn_int4  ('IdEntity',       v_req);
x_code_entity := xm.f_json_text     ('CodeEntity',     v_req);
x_code_lang   := xm.f_json_text     ('CodeLanguage',   v_req);

x_id_lang     := xm.f_json_nn_int4  ('IdLanguage',    v_req);                                                      
x_id_object   := xm.f_json_nn_int4  ('IdObject',      v_req);
x_id_reg      := xm.f_json_nn_int8  ('IdReg',         v_req);

z_name        := xm.f_json_text     ('NameObject',    v_req);
z_short       := xm.f_json_text     ('NameShort',     v_req);
z_note        := xm.f_json_text     ('NoteObject',    v_req);

b_name        := xm.f_json_boolean  ('UpdateNameObject',   false,   v_req);
b_short       := xm.f_json_boolean  ('UpdateNameShort',    false,   v_req);
b_note        := xm.f_json_boolean  ('UpdateNoteObject',   false,   v_req);

x_id_lang     := xm.f_get_id_lang   (x_id_lang,     x_code_lang);
x_id_entity   := xm.f_get_id_entity (x_id_entity, x_code_entity);

-------------------------------------------------------------------------------------------------------------------------------------------------------

b_access := ro.is_classifier_editor(i_invoker) OR ro.is_deputy(i_invoker) OR ro.is_sec_admin(i_invoker);

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = x_code_entity and flag_hr )  THEN
  b_access  := ro.is_hr_chief(i_invoker);
END IF;

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = x_code_entity and flag_wms )  THEN
  b_access  := ro.is_w_chief(i_invoker);
END IF;

if (b_access = false) then
  o_error := 60009;
  x_msg   := 'You do not have permission to change the name of objects for this classifier';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;

-------------------------------------------------------------------------------------------------------------------------------------------------------



IF EXISTS ( SELECT * FROM xm.a_entity WHERE flag_update = FALSE AND (f_code ilike x_code_entity) ) THEN
  o_error  := 60052; 
  x_msg    := 'This classifier is blocked for changing existing objects'; 
  x_note   := 'The database settings do not suggest changing objects of this classifier';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;



if (x_id_reg > 0) THEN ---- Задан ID REG. Значит все остальные переменные можно взять из таблицы регистрации объектов ----
  SELECT id_object, id_entity INTO x_id_object, x_id_entity FROM xm.a_reg WHERE id_reg = x_id_reg;
ELSE
  x_id_entity   := xm.f_get_id_entity   (x_id_entity, x_code_entity);
END IF;

x_code_entity   := xm.f_get_code_entity (x_id_entity, x_code_entity);

IF x_code_entity = x_empty THEN
  o_error := 60019; x_msg := 'Could not find the object using the identifiers you specified';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


---- Ни один логический переключатель (показывающий на необходимость изменения соответствующего столбца) не равен TRUE ----
IF ( ( b_name OR b_short OR b_note ) = FALSE ) THEN 
  o_error := 60041; x_msg := 'The client request variables specify that none of the text properties should be changed';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;



---- Надо проверить а есть ли вообще строка с названиями на данном языке ----
b_row_exists := EXISTS (SELECT * FROM xc.t_classifier WHERE id_entity = x_id_entity AND id_object = x_id_object AND id_lang = x_id_lang );
b_update_cmd := b_row_exists;

IF  ( b_row_exists = FALSE )  THEN

     ---- Если на данном языке вообще нет строки, то нужно использовать INSERT INTO а не UPDATE ----
     x_id_reg := xm.f_get_id_reg(x_id_entity, x_code_entity, x_id_object);

     INSERT INTO xc.t_classifier
       (id_object, id_entity, id_lang, id_reg, f_name, f_short, f_note)
     VALUES
       (x_id_object, x_id_entity, x_id_lang, x_id_reg, z_name, z_short, z_note);

END IF;

 
IF b_name  AND  b_update_cmd  THEN
  
    SELECT f_name INTO z_old_name FROM xc.t_classifier WHERE id_entity = x_id_entity AND id_object = x_id_object AND id_lang = x_id_lang;
    z_old_name := COALESCE(z_old_name, 'NULL');
    
    UPDATE xc.t_classifier
      SET f_name = z_name 
        WHERE id_entity = x_id_entity AND id_object = x_id_object AND id_lang = x_id_lang; 
    GET DIAGNOSTICS x_row_count = ROW_COUNT;

END IF;

IF b_short AND  b_update_cmd  THEN
    UPDATE xc.t_classifier
      SET f_short = z_short
        WHERE id_entity = x_id_entity AND id_object = x_id_object AND id_lang = x_id_lang;
END IF;

IF b_note  AND  b_update_cmd  THEN
    UPDATE xc.t_classifier
      SET f_note = z_note
        WHERE id_entity = x_id_entity AND id_object = x_id_object AND id_lang = x_id_lang;
END IF;


x_pak := json_agg(query1) FROM
(
  SELECT * FROM xc.rs_object_names(i_lang, x_id_object, x_id_entity, x_code_entity) 
  WHERE 
  "IdLanguage"   = x_id_lang 
) query1;



IF b_name AND x_row_count = 1 THEN
  x_note := z_old_name || ' --> ' || z_name;
  call xm.p_event
      (
      v_id_person    := i_invoker,
      v_id_lang      := i_lang,
      v_id_msg       := 60410,
      v_id_log_level := cn.log_level_info(),

      v_id_entity    := x_id_entity,
      v_id_object    := x_id_object,
      v_id_reg       := x_id_reg,

      v_code_entity  := x_code_entity,
      v_code_object  := null,
      v_code_lang    := null,

      v_name_object  := z_name,
      v_desc_object  := x_empty,
      v_prop_object  := 'Name',
      v_text_event   := x_note,
      v_note_event   := x_empty,

      v_code_request := x_empty,
      v_request      := x_empty,
      v_module       := x_empty,
      v_state        := x_empty,
      v_exc          := x_empty,
      v_table        := x_table,

      v_id_event     := x_id_event
      );
END IF;





o_res := xm.f_return_code(o_error, x_id_object, 0, x_empty, x_empty, v_req);
o_res := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, 'Names of one object', 'Names of one object');

/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS

 x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; 
 x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

CALL xm.p_event
  (
  v_id_person => i_invoker,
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
  v_note_event   => x_empty,
  v_code_request => v_code,

  v_request      => v_req,
  v_module       => x_proc,

  v_state        => x_state,
  v_exc          => x_exc,
  v_table        => x_table,
  v_id_event     => x_id_event
  );

 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$$;