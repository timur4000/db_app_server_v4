CREATE PROCEDURE xm.p_attachment_insert_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN v_id_object bigint, IN v_code_entity text, IN v_id_type integer, IN v_len_file integer, IN v_group_code text, IN v_group_name text, IN v_hash_file text, IN v_ext_file text, IN v_name_file text, IN v_note_file text, IN v_desc_file text, IN v_data_file_base64 text, IN v_data_file_array bytea)
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_msg	         TEXT := '';
  x_exc		       TEXT := '';
  x_pak          TEXT := '';
  x_com          TEXT := '';
  x_note		     TEXT := '';
  x_table	       TEXT := '';
  x_state        TEXT := '';
  x_empty        TEXT := '';
  x_id_event     BIGINT   := 0;
  x_proc         TEXT         := 'xm.p_attachment_insert_inner'; b_access BOOLEAN;
  d_current      TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  x_access         BOOLEAN  := false;
  x_id_collection  BIGINT   := 0;
  x_id_file        BIGINT   := 0;
  x_id_attachment  BIGINT   := 0;
  x_id_reg         BIGINT   := 0;
  vi_entity        BIGINT   := 0;

  x_id_employee    INTEGER;
  
BEGIN

/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

v_data_file_array := COALESCE( v_data_file_array, ''::BYTEA );

x_access := ro.is_admin_or_deputy(i_invoker) OR ro.is_sec_admin(i_invoker);

IF x_access = false AND v_code_entity = cx.entity_person() THEN
   x_id_employee := fn.int8_to_int4(v_id_object);
   x_access      := ro.is_hr_manager(i_invoker, x_id_employee);
END IF;

if (x_access = false) AND (v_code_entity=cx.entity_person()) AND (v_id_object = i_invoker) then
  x_access := true;
end if;

if (x_access = false) then
  o_error := 60009;
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;



IF  
  ( v_id_type != fn.file_type_text() )  
  AND  
  ( COALESCE ( LENGTH ( v_data_file_array ), 0 ) < 100 ) 
  AND 
  ( LENGTH ( COALESCE ( v_data_file_base64, x_empty ) ) < 100 )
THEN
  o_error  := 60001;  x_msg  := 'Missing data for the file or the file is too small (less than 100 bytes)';
  o_res := xm.f_return_code(o_error, x_id_attachment, 0, x_msg, x_note);
RETURN; END IF;



IF (  COALESCE ( LENGTH ( v_data_file_array ), 0 ) < 100  ) THEN
  v_data_file_array := decode(v_data_file_base64, 'base64')::BYTEA;
END IF;



IF  ( v_id_type != fn.file_type_text() )  AND  ( COALESCE ( LENGTH ( v_data_file_array ), 0 ) < 100 ) THEN
  o_error  := 60001;  x_msg  := 'Missing data for the file or the file is too small (less than 100 bytes)';
  o_res := xm.f_return_code(o_error, x_id_attachment, 0, x_msg, x_note );
RETURN; END IF;



v_data_file_base64 := x_empty;

IF ( LENGTH ( COALESCE (v_hash_file, x_empty) ) < 128 ) THEN
  v_hash_file :=  fx.hash_sha_512(v_data_file_array);
END IF;

IF v_len_file <= 0 THEN
  v_len_file := LENGTH(v_data_file_array);
END IF;

vi_entity := xm.f_get_id_entity(0, v_code_entity);

IF vi_entity < 1 THEN
  o_error  := 60041;  x_msg  := 'Wrong entity code'; x_note := v_code_entity;
  o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note);
RETURN; END IF;


SELECT id_reg INTO x_id_reg FROM xm.a_reg WHERE id_entity = vi_entity and id_object = v_id_object and id_object > 0;

x_id_reg := fn.not_null(x_id_reg);

IF x_id_reg < 1 THEN
  o_error  := 60001;  x_msg  := 'Could not find registration ID of the object'; x_note := v_code_entity;
  o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note);
RETURN; END IF;


---- Попробуем найти идентификатор коллекции для данной сущности, если он существует ----
SELECT id_collection INTO x_id_collection FROM xm.t_file_collection WHERE id_object = v_id_object AND id_entity = vi_entity;

x_id_collection := COALESCE(x_id_collection, 0);

if (x_id_collection = 0) then ---- Для данной сущности не было создано коллекции, тогда создадим её ----
  insert into xm.t_file_collection 
    ( id_entity,  id_object,  id_reg  )
  VALUES                           
    (   vi_entity,   v_id_object, x_id_reg  ) returning id_collection into x_id_collection;
end IF;


---- Попробуем найти файл с таким же хэшем и такой же длиной - работает подсистема дедупликации файлов ----
if ( v_id_type != fn.file_type_text() ) then
  ---- Подсистема дедупликации не работает с файлами типа PLAIN TEXT ----
  select id_file into x_id_file from xm.t_file_data where id_file > 0 AND f_length > 0 AND f_length = v_len_file and f_hash = v_hash_file;
  x_id_file := COALESCE(x_id_file, 0);
end if;


if (x_id_file = 0) then ---- Файл с такой длиной и таким хэшем не найден ----
  insert into xm.t_file_data (f_length, f_hash, f_data) VALUES  (v_len_file,v_hash_file, v_data_file_array ) returning id_file INTO x_id_file;
  v_data_file_array := 'abc'::BYTEA;
end if;


insert into xm.t_file_attachment
  ( id_collection,        id_file,     id_type,    f_ext,     f_name,  f_group, id_creator  )
VALUES
  ( x_id_collection,    x_id_file,   v_id_type,  v_ext_file,   v_name_file, v_group_code, i_invoker )
RETURNING
  id_attachment into x_id_attachment;


INSERT INTO xm.t_file_attachment_txt (id_attachment, id_lang, f_group, f_desc, f_note)
VALUES (x_id_attachment, i_lang, v_group_name, v_desc_file, v_note_file);



  ---- Если название группы не соответствует таковому у других строк (той же коллекции!), то новое название считаем приоритетным и обновим название группы у других строк, у которых тот же код группы ----
  SELECT f_group INTO x_note FROM xm.t_file_attachment WHERE id_collection = x_id_collection AND id_attachment = x_id_attachment;

  x_note := fx.not_null(x_note);

  IF x_note != x_empty THEN

    UPDATE xm.t_file_attachment_txt t1 ---- Изменить название группы (НЕ КОД!) для всех вложений объекта у которых тот же самый КОД ГРУППЫ ---- 
    SET  f_group = v_group_name
    FROM
      (
        select a1.id_attachment
        from xm.t_file_attachment a1
        where  a1.id_collection = x_id_collection AND a1.f_group = x_note
      ) t2

    WHERE t1.id_lang = i_lang AND t1.id_attachment != x_id_attachment AND t1.id_attachment = t2.id_attachment;

  END IF;














o_list  := cx.empty_json_collection();
o_error := 0;
o_res   := xm.f_return_code(o_error, x_id_attachment, 0, x_msg, x_note, v_req, x_pak);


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