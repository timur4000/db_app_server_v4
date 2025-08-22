CREATE PROCEDURE xc.p_classifier_update_one_cell_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_info text, IN v_code_req text, IN vi_entity integer, IN vx_entity text, IN vx_column_name text, IN vi_reg bigint DEFAULT 0, IN vi_object integer DEFAULT 0, IN vi_object_new integer DEFAULT 0, IN vi_parent integer DEFAULT 0, IN vx_code text DEFAULT ''::text, IN vx_rank text DEFAULT ''::text, IN vx_tag text DEFAULT ''::text, IN vx_name text DEFAULT ''::text, IN vx_short text DEFAULT ''::text, IN vx_note text DEFAULT ''::text)
    LANGUAGE plpgsql
    AS $_$
DECLARE

 x_msg	       TEXT := '';
 x_exc		     TEXT := '';
 x_req         TEXT := '';
 x_pak         TEXT := '';
 x_com         TEXT := '';
 x_note		     TEXT := '';
 x_table	     TEXT := '';
 x_state       TEXT := '';
 x_empty       TEXT := '';
 x_prop        TEXT := '';

 x_row_count   BIGINT   := 0;
 x_id_event    BIGINT   := 0;
 x_proc        TEXT     := 'xc.p_classifier_update_one_cell_inner'; b_access BOOLEAN;  b_reg BOOLEAN;
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

 x_id_parent                INTEGER;
 x_allowed_max_level        INTEGER;
 x_existing_max_level_1     INTEGER;
 x_existing_max_level_2     INTEGER;

 z_object TEXT; z_code TEXT; z_name TEXT; z_parent TEXT;

BEGIN
/* =================================================================================================================================================== */
o_error := 0; o_list := x_empty; o_res := xm.f_return_code(o_error);

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

-------------------------------------------------------------------------------------------------------------------------------------------------------

b_access := ro.is_classifier_editor(i_invoker) OR ro.is_admin_or_deputy(i_invoker);

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = vx_entity and flag_hr )  THEN
  b_access  := ro.is_hr_chief(i_invoker);
END IF;

IF (b_access = false) AND EXISTS (  select * from xm.a_entity_aor where f_code = vx_entity and flag_wms )  THEN
  b_access  := ro.is_w_chief(i_invoker);
END IF;

if (b_access = false) then
  o_error := 60009;
  x_msg   := 'You do not have permission to update records for a classifier of this type';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;
-------------------------------------------------------------------------------------------------------------------------------------------------------


vi_entity := xm.f_get_id_entity   (vi_entity, vx_entity);
vx_entity := xm.f_get_code_entity (vi_entity, vx_entity);

IF (vi_entity < 1) OR (vx_entity = x_empty) THEN
  o_error := 60041; x_msg := 'Incorrect entity';  
  o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;


vi_reg := fn.not_null(vi_reg);

IF vi_reg != 0 AND NOT EXISTS(select * from xm.a_reg where id_entity = vi_entity and id_reg = vi_reg) then
  o_error := 60041; x_msg   := 'Incorrect object registration ID';
  o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

IF vi_reg != 0 THEN ---- Находим id_object по известному значению id_reg ----
   SELECT id_object into vi_object FROM xc.f_select_v1(vx_entity) a1 where a1.id_reg = vi_reg;
ELSE                ---- Находим id_reg по известному значению id_object ----
   SELECT id_reg     into vi_reg   FROM xc.f_select_v1(vx_entity) a1 where a1.id_object = vi_object;
END IF;

o_list  := xc.f_select_as_json_v1(vx_entity, i_lang, x_empty, vi_object);




vx_column_name := REPLACE(vx_column_name, '_', '');

vi_parent := COALESCE(vi_parent, 0);
o_error   := 60001;

x_table   := 'xc.c_' || vx_entity;
x_com     := vx_entity;

--------------------------------------------------------------------------------------------------------------------------------------

IF NOT EXISTS(SELECT * FROM xc.f_select_v1(vx_entity, 0)) THEN
  o_error  := 60051; x_msg    := 'The classifier does not contain a default object (with id = 0)'; x_note   := 'The code of the classifier = ' || vx_entity;
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

--------------------------------------------------------------------------------------------------------------------------------------

IF EXISTS ( SELECT * FROM xm.a_entity WHERE flag_update = FALSE AND (f_table ilike x_table OR f_code ilike vx_entity) ) THEN
  o_error  := 60052; x_msg    := 'This classifier is blocked for changing existing objects'; x_note   := 'The database settings do not suggest changing objects of this classifier';
  o_res    := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; END IF;

---- Проверим, разрешается ли менять значение данного свойства или может быть это запрещено ----
x_prop := xc.f_get_inner_column_name(vx_column_name);

CALL xc.p_classifier_update_one_cell_check(o_res => o_res, o_error => o_error, vi_object => vi_object, vx_entity => vx_entity, vx_column_name => vx_column_name, vx_prop_name => x_prop, vx_note => x_note, vx_req => x_req, vx_pak => x_pak, vx_com => x_com);
IF xm.f_get_error_number(o_res) != 0 THEN RETURN; END IF;

---- Находим текущий id_parent объекта ----
SELECT id_parent INTO x_id_parent FROM xc.f_select_v1(vx_entity) where id_object = vi_object;
z_parent    := CASE WHEN x_id_parent IS NULL THEN 'NULL' ELSE x_id_parent::TEXT END;
x_id_parent := fn.not_null(x_id_parent);


---- Добавим строку с названиями (на указанном языке) ----
IF NOT EXISTS(select * from xc.t_classifier where id_object = vi_object AND id_entity = vi_entity AND id_lang = i_lang) then   
  insert into xc.t_classifier(id_object, id_entity, id_lang, id_reg, f_name, f_short, f_note) 
  VALUES (vi_object, vi_entity, i_lang, vi_reg, x_empty, x_empty, x_empty); 
END IF;

SELECT id_object::TEXT, f_code, f_name INTO z_object, z_code, z_name FROM xc.f_select_n2(vx_entity, i_lang) WHERE id_object = vi_object;

--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'NameObject' THEN ---- Название объекта ----

   vx_name := fx.not_null(vx_name);
   IF vx_name = x_empty THEN
     o_error  := 60057; x_msg := 'The name of an object should not be empty'; x_note := ''; o_res := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);
   RETURN; END IF;

   UPDATE xc.t_classifier SET f_name = vx_name WHERE id_object = vi_object AND id_entity = vi_entity AND id_lang = i_lang AND f_name != vx_name; 
   GET DIAGNOSTICS x_row_count = ROW_COUNT;

   IF x_row_count = 1 THEN
     x_note := z_name || ' --> ' || vx_name;
     call xm.p_event
        (
         v_id_person    := i_invoker,
         v_id_lang      := i_lang,
         v_id_msg       := 60410,
         v_id_log_level := cn.log_level_info(),

         v_id_entity    := vi_entity,
         v_id_object    := vi_object,
         v_id_reg       := vi_reg,

         v_code_entity  := vx_entity,
         v_code_object  := z_code,
         v_code_lang    := null,

         v_name_object  := z_name,
         v_desc_object  := x_empty,
         v_prop_object  := 'Name',
         v_text_event   := x_note,
         v_note_event   := x_empty,

         v_code_request := v_code_req,
         v_request      := x_empty,
         v_module       := x_empty,
         v_state        := x_empty,
         v_exc          := x_empty,
         v_table        := x_table,

         v_id_event     := x_id_event
        );
   END IF;

END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'NameShort' THEN ---- Краткое название объекта ----
  vx_short := TRIM(COALESCE(vx_short, x_empty));
  UPDATE xc.t_classifier SET f_short = vx_short WHERE id_object = vi_object AND id_entity = vi_entity AND id_lang = i_lang AND f_short != vx_short;  GET DIAGNOSTICS x_row_count = ROW_COUNT;
END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'NoteObject' THEN ---- Примечание ----
  vx_note := TRIM(COALESCE(vx_note, x_empty));
  UPDATE xc.t_classifier SET f_note = vx_note WHERE id_object = vi_object AND id_entity = vi_entity AND id_lang = i_lang AND f_note != vx_note; GET DIAGNOSTICS x_row_count = ROW_COUNT;
END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'TagObject' THEN ---- Служебная информация ----
  vx_tag := TRIM(COALESCE(vx_tag, x_empty));
  EXECUTE (' UPDATE ' || x_table || ' SET f_tag = $2 WHERE id_object = $1'  ) USING  vi_object, vx_tag;  GET DIAGNOSTICS x_row_count = ROW_COUNT;
END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'RankObject' THEN ---- Текст для сортировки строк ----
  vx_rank := fx.not_null(vx_rank);
  EXECUTE (' UPDATE ' || x_table || ' SET f_rank = $2 WHERE id_object = $1' ) USING  vi_object, vx_rank; GET DIAGNOSTICS x_row_count = ROW_COUNT;
END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'CodeObject' THEN ---- Уникальный текстовый код объекта ----
  
  vx_code := fx.not_null(vx_code);

  IF vx_code = x_empty THEN      vx_code := vi_object::TEXT;     END IF;

  IF EXISTS(select * from xc.f_select_v1(vx_entity) where f_code = vx_code and id_object != vi_object) THEN
    o_error  := 60043; x_msg := 'An object with the specified unique code already exists'; x_note := '';
    o_res    := xm.f_return_code(o_error, vi_object_new, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;

  EXECUTE (' UPDATE ' || x_table || ' SET f_code = $2 WHERE id_object = $1' ) USING  vi_object, vx_code; GET DIAGNOSTICS x_row_count = ROW_COUNT;

  IF x_row_count = 1 THEN
    x_note := z_code || ' --> ' || vx_code;
    call xm.p_event
    (
      v_id_person    := i_invoker,
      v_id_lang      := i_lang,
      v_id_msg       := 60420,
      v_id_log_level := cn.log_level_info(),

      v_id_entity    := vi_entity,
      v_id_object    := vi_object,
      v_id_reg       := vi_reg,

      v_code_entity  := vx_entity,
      v_code_object  := vx_code,
      v_code_lang    := null,

      v_name_object  := z_name,
      v_desc_object  := x_empty,
      v_prop_object  := 'Code',
      v_text_event   := x_note,
      v_note_event   := x_empty,

      v_code_request := v_code_req,
      v_request      := x_empty,
      v_module       := x_empty,
      v_state        := x_empty,
      v_exc          := x_empty,
      v_table        := x_table,

      v_id_event     := x_id_event
    );
  END IF;


END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'IdObject' THEN  ---- Идентификатор объекта ----
  
  vi_object := ABS((COALESCE(vi_object, 0)));
  
  IF EXISTS(select * from xc.f_select_v1(vx_entity, vi_object_new)) THEN
    o_error  := 60028; x_msg    := 'An object with the specified ID already exists'; x_note   := '';
    o_res    := xm.f_return_code(o_error, vi_object_new, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;

  Begin ---- В таблице xc.t_classifier нет FOREIGN KEY на конкретный классификатор, поэтому вся защита логической целостности находится здесь ----
          
    EXECUTE (' UPDATE ' || x_table || ' SET id_object = $2 WHERE id_object = $1' ) USING  vi_object, vi_object_new; GET DIAGNOSTICS x_row_count = ROW_COUNT;
    
    UPDATE xc.t_classifier SET id_object = vi_object_new WHERE id_reg = vi_reg and id_object = vi_object AND id_entity = vi_entity;

    IF EXISTS ( SELECT * from xm.a_reg WHERE id_entity = vi_entity AND id_object = vi_object_new ) THEN
        ---- В таблице регистрации по какой-то причине есть запись с идентификатором vi_object_new, хотя по идее её не должно быть ----
        DELETE FROM xm.a_reg WHERE id_entity = vi_entity AND id_object = vi_object_new;
    END IF;
  
    b_reg := xm.f_register_id_object_after_updating(vi_reg, vi_entity, x_empty, vi_object, vi_object_new,true);

  EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS
    
    x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME;
    x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
    o_error := 60015;
  
  End;

  IF o_error != 0 THEN
    x_note := x_msg; x_msg  := 'Failed to change an object ID';
    o_res  := xm.f_return_code(o_error, vi_object, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;
     
  vi_object := vi_object_new;

  IF x_row_count = 1 AND o_error = 0 THEN
    x_note := z_object || ' --> ' || vi_object_new::TEXT;
    call xm.p_event
        (
        v_id_person    := i_invoker,
        v_id_lang      := i_lang,
        v_id_msg       := 60430,
        v_id_log_level := cn.log_level_info(),

        v_id_entity    := vi_entity,
        v_id_object    := vi_object,
        v_id_reg       := vi_reg,

        v_code_entity  := vx_entity,
        v_code_object  := z_code,
        v_code_lang    := null,

        v_name_object  := z_name,
        v_desc_object  := x_empty,
        v_prop_object  := 'ID',
        v_text_event   := x_note,
        v_note_event   := x_empty,

        v_code_request := v_code_req,
        v_request      := x_empty,
        v_module       := x_empty,
        v_state        := x_empty,
        v_exc          := x_empty,
        v_table        := x_table,

        v_id_event     := x_id_event
        );
  END IF;

END IF;
--------------------------------------------------------------------------------------------------------------------------------------



--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'IdParent' THEN

  x_existing_max_level_1   := xm.f_max_existing_level   ( vi_entity,   vx_entity );
  x_allowed_max_level      := xm.f_get_entity_max_level ( vi_entity,   vx_entity );

  IF x_allowed_max_level < 1 THEN
    o_error  := 60001; x_msg  := 'This classifier does not support object hierarchy'; x_note   := 'In this classifier you cannot perform operations related to object hierarchy';
    o_res    := xm.f_return_code(o_error, vi_object, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;

END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'IdParent' THEN  ---- Изменение иерархии объекта ----

  IF (vi_parent = vi_object) OR (vi_parent = x_id_parent) OR (vi_parent < 0) THEN
    o_error  := 60041; x_msg    := 'Incorrect parent object ID'; x_note   := 'Failed to change a hierarchy of an object';
    o_res    := xm.f_return_code(o_error, vi_object, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;

  IF NOT EXISTS(SELECT * FROM xc.f_select_v1(vx_entity, vi_parent)) THEN
    o_error  := 60041; x_msg    := 'Incorrect parent object ID'; x_note   := 'Failed to change a hierarchy of an object';
    o_res    := xm.f_return_code(o_error, vi_object, 0, x_msg, x_note, v_req, x_pak, x_com);
  RETURN; END IF;

END IF;
--------------------------------------------------------------------------------------------------------------------------------------
IF vx_column_name ilike 'IdParent' THEN  ---- Изменение иерархии объекта ----

      Begin
      
        EXECUTE (' UPDATE ' || x_table || ' SET id_parent = $2 WHERE id_object = $1' ) USING  vi_object, vi_parent; GET DIAGNOSTICS x_row_count = ROW_COUNT;
        ---- Измерим наибольший уровень иерархии всех строк в данном классификаторе после команды UPDATE ----
        x_existing_max_level_2   := xm.f_max_existing_level   (vi_entity,   vx_entity);
      
        ---- Если операция изменения IdParent не уменьшила максимальный уровень вложенности и при этом имеется нарушение наибольшей разрешённой вложенности то это ошибка ----
        IF x_existing_max_level_1 <= x_existing_max_level_2 AND x_existing_max_level_2 > x_allowed_max_level THEN
          ---- Слишком глубокая вложенность объектов ----
          RAISE EXCEPTION 'Object nesting is too deep'; ---- Данная инструкция откатит транзакцию обратно ----
        END IF;

        IF EXISTS(select * from xc.f_cycle_path_v1(vx_entity)) THEN
          ---- Нарушение логики иерархии объектов (обнаружена циклическая ссылка в системе "родитель-потомок") ----
          RAISE EXCEPTION 'The changes were not applied due to a violation of the object hierarchy logic'; ---- Данная инструкция откатит транзакцию обратно ----
        END IF;
      
      EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS
        x_msg   = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME;
        x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
        o_error := 60015;
      End;
      
      IF o_error != 0 AND fb.string_contains_all_substrings(x_msg, 'nesting', 'too', 'deep') THEN
        x_note   := 'The limit of the level of hierarchical nesting allowed for this type of object has been reached'; x_com := x_note;
      END IF;
      
      IF o_error != 0 THEN
        x_note := x_msg; x_msg  := 'Failed to change a hierarchy of an object'; 
        o_res  := xm.f_return_code(o_error, vi_object, 0, x_msg, x_note, v_req, x_pak, x_com);
      RETURN; END IF;

      IF x_row_count = 1 AND o_error = 0 THEN
        x_note := z_parent || ' --> ' || vi_parent::TEXT;
        call xm.p_event
            (
            v_id_person    := i_invoker,
            v_id_lang      := i_lang,
            v_id_msg       := 60440,
            v_id_log_level := cn.log_level_info(),

            v_id_entity    := vi_entity,
            v_id_object    := vi_object,
            v_id_reg       := vi_reg,

            v_code_entity  := vx_entity,
            v_code_object  := z_code,
            v_code_lang    := null,

            v_name_object  := z_name,
            v_desc_object  := x_empty,
            v_prop_object  := 'Parent ID',
            v_text_event   := x_note,
            v_note_event   := x_empty,

            v_code_request := v_code_req,
            v_request      := x_empty,
            v_module       := x_empty,
            v_state        := x_empty,
            v_exc          := x_empty,
            v_table        := x_table,

            v_id_event     := x_id_event
            );
      END IF;
 
END IF;
--------------------------------------------------------------------------------------------------------------------------------------

---- Данная процедура проанализирует количество строк, которые были изменены и вернёт o_res и o_error в соответствии с результатом анализа (или выбросит EXCEPTION если число измененных строк превысит единицу чего быть не должно при нормальном течении событий) ----
CALL xc.p_classifier_update_one_cell_check ( o_res => o_res, o_error => o_error, vi_row_count => x_row_count, vi_object => vi_object, vi_lang => i_lang, vx_entity => vx_entity, vx_error => null, vx_msg => x_msg, vx_note => x_note, vx_req => x_req, vx_pak => x_pak, vx_com => x_com );

o_list  := xc.f_select_as_json_v1(vx_entity, i_lang, x_empty, vi_object);
o_res   := xm.f_return_code(o_error, vi_object, 0, x_msg, x_note, v_req, x_empty, x_com);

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
v_code_request => x_empty,

v_request      => x_req,
v_module       => x_proc,

v_state        => x_state,
v_exc          => x_exc,
v_table        => x_table,
v_id_event     => x_id_event
);


 o_res := xm.f_return_code(o_error, i_invoker, x_id_event, x_msg, x_note, v_req, x_pak, x_com);
 
END;
$_$;