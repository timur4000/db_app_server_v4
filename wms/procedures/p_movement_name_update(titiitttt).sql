CREATE PROCEDURE wms.p_movement_name_update(INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text)
    LANGUAGE plpgsql
    AS $$
DECLARE

   x_msg	       TEXT := '';
   x_exc		     TEXT := '';
   x_pak         TEXT := '';
   x_com         TEXT := '';
   x_note		     TEXT := '';
   x_table	     TEXT := '';
   x_state       TEXT := '';
   x_empty       TEXT := '';
  
   x_id_event     BIGINT   := 0;
   b_access       BOOLEAN;
  
   x_proc         TEXT     := 'wms.p_movement_name_update'; 
   d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;
  
   x_id_reg       INT8;
   x_id_lang      INT4;
   x_id_object    INT8;

   z_id_entity    INT4;
   x_code_lang    TEXT;


   x_id_entity1    INT4;
   x_id_entity2    INT4;
   x_id_entity3    INT4;

   z_code_entity   TEXT;
  
   x_code_entity1  TEXT;
   x_code_entity2  TEXT;
   x_code_entity3  TEXT;

   b_row_exists   BOOLEAN := TRUE; ---- Существует ли вообще строка с названиями на данном языке ----
   b_update_cmd   BOOLEAN := TRUE; ---- Следует ли применить команду UPDATE (если нет то нужно применить INSERT INTO) ----
   
   z_name      TEXT;     z_note           TEXT;  
   b_name      BOOLEAN;  b_note        BOOLEAN;   

BEGIN  ---- Изменить название одного объекта на одном языке (язык указан в атрибуте RecordLanguage) ----

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;


x_code_entity1 := cx.entity_mov_arrival();
x_code_entity2 := cx.entity_mov_transfer();
x_code_entity3 := cx.entity_mov_consumption();

x_id_entity1   := xm.f_get_id_entity(x_code_entity1, true);
x_id_entity2   := xm.f_get_id_entity(x_code_entity2, true);
x_id_entity3   := xm.f_get_id_entity(x_code_entity3, true);


x_code_lang   := xm.f_json_text      ('CodeLanguage',  v_req);
x_id_lang     := xm.f_json_nn_int4   ('IdLanguage',    v_req);                                                      
x_id_reg      := xm.f_json_nn_int8   ('IdReg',         v_req);
x_id_object   := xm.f_json_nn_int8   ('IdObject',      v_req);      

z_name        := xm.f_json_text      ('NameObject',    v_req);
z_note        := xm.f_json_text      ('NoteObject',    v_req);
b_name        := xm.f_json_boolean   ('UpdateName',    false,   v_req);
b_note        := xm.f_json_boolean   ('UpdateNote',    false,   v_req);

x_id_lang     := xm.f_get_id_lang    (x_id_lang,     x_code_lang);

-------------------------------------------------------------------------------------------------------------------------------------------------------
b_access := ro.is_w_chief(i_invoker) OR ro.is_w_manager(i_invoker) OR ro.is_admin_or_deputy(i_invoker);

if (b_access = false) then
  o_error := 60009;
  x_msg   := 'You have no permission to change a name of the specified object';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;
-------------------------------------------------------------------------------------------------------------------------------------------------------



if (x_id_reg > 0) THEN ---- Задан ID REG. Значит все остальные переменные можно взять из таблицы регистрации объектов ----

  SELECT id_object, id_entity INTO x_id_object, z_id_entity FROM xm.a_reg WHERE id_reg = x_id_reg;

  IF (z_id_entity != x_id_entity1) AND (z_id_entity != x_id_entity2) AND (z_id_entity != x_id_entity3) THEN
    o_error := 60041; x_msg := 'Incorrect object registration ID specified';
    o_res   := xm.f_return_code(o_error, x_id_reg, 0,x_msg, x_note, v_req);
  RETURN; END IF;

END IF;



IF fn.not_null(x_id_object) < 1 THEN
  o_error := 60019; x_msg := 'Could not find the object using the identifiers you specified';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


---- Ни один логический переключатель (показывающий на необходимость изменения соответствующего столбца) не равен TRUE ----
IF ( ( b_note OR b_name ) = FALSE ) THEN
  o_error := 60041; x_msg := 'The client request variables specify that none of the text properties should be changed';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


---- Надо проверить а есть ли вообще строка с названиями на данном языке ----
b_row_exists := EXISTS (SELECT * FROM wms.mv_main_txt WHERE id_mov = x_id_object AND id_lang = x_id_lang );
b_update_cmd := b_row_exists;

IF  ( b_row_exists = FALSE )  THEN

     z_code_entity := xm.f_get_code_entity(z_id_entity, null);
  
     ---- Если на данном языке вообще нет строки, то нужно использовать INSERT INTO а не UPDATE ----
     x_id_reg := xm.f_get_id_reg(z_id_entity, z_code_entity, x_id_object);

     INSERT INTO wms.mv_main_txt
       (id_mov, id_lang, f_name, f_note)
     VALUES
       (x_id_object, x_id_lang, z_name, z_note);

END IF;

 
IF b_name  AND  b_update_cmd  THEN
    UPDATE wms.mv_main_txt    SET f_name = z_name WHERE id_mov = x_id_object AND id_lang = x_id_lang;
END IF;

IF b_note  AND  b_update_cmd  THEN
    UPDATE wms.mv_main_txt    SET f_note = z_note WHERE id_mov = x_id_object AND id_lang = x_id_lang;
END IF;


x_pak := json_agg(query1) FROM ---- Вернём только одну запись, ту, которая была изменена ----
(
  SELECT

    a1.*,
    a2.f_name as "NameLanguage",
    CASE WHEN a1."IdLanguage" = i_lang THEN 1 ELSE 0 END as "IsCurrentLanguage"

  FROM wms.rs_one_movement_name(x_id_object, null) a1 ---- Второй аргумент = NULL это значит что будут выданы имена на всех языках ----
    LEFT JOIN  (select * from xm.a_lang_txt where id_lang = i_lang) a2  ON a1."IdLanguage" = a2.id_object
        WHERE a1."IdLanguage" = x_id_lang /* NOT i_lang */ 
) query1;

x_pak := fx.check_collection_is_not_null(x_pak);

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