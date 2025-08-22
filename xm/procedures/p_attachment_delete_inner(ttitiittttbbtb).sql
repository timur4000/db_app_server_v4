CREATE PROCEDURE xm.p_attachment_delete_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_attachment bigint, IN vi_reg bigint, IN vx_entity text, IN vi_object bigint)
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
 x_id_event    BIGINT   := 0; b_access BOOLEAN;
 x_proc        TEXT     := 'xm.p_attachment_delete_inner'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_file BIGINT; x_id_attachment BIGINT; x_id_collection  BIGINT; x_rec record;
  
 cur_attachment   cursor(v_id_collection bigint) for select * FROM xm.t_file_attachment where id_collection = v_id_collection;

 vi_entity  INTEGER := xm.f_get_id_entity(vx_entity); 
 vi_person  INTEGER := 0; 

BEGIN
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

/*

Процедура работает в трёх  режимах:

1. Если указан ID вложения  vi_attachment, то будет удалено именно это вложение 
   (а также и файл, если на данный файл больше не ссылается ни одно вложение)

2. Если указан код сущности vx_entity и идентификатор сущности vi_object то будут удалены все вложения для этой сущности.

3. Если указан ID reg сущности, то будут удалены все вложения для этой сущности.

Во всех режимах после удаления вложений, процедура проверит, следует ли удалять также файлы вложений.
Будут удалены все файлы, на которые не ссылается ни одно вложение.

*/

b_access := 
  ro.is_admin_or_deputy(i_invoker) 
  OR 
  ro.is_sec_admin(i_invoker);



IF (vx_entity = cx.entity_person() ) THEN
  vi_person := fn.int8_to_int4(vi_object, 0);
END IF;





IF 

(  (b_access = false)   AND   (vx_entity = cx.entity_person() ) )  

AND

( 
  (vi_object = i_invoker)                             ---- Пользователь может удалить свои вложения ----
    OR 
  ro.is_hr_manager(i_invoker, vi_person) ---- HR менеджер подразделения также имеет на это полномочия ---- 
    OR  
  ro.is_hr_chief(i_invoker)              ---- Главный HR менеджер имеет полномочия ---- 
) THEN
  
  b_access := true;
  
END IF;


if (b_access = false) then
  o_error := 60009;  o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak);
RETURN; end if;



---- Если задан код сущности и идентификатор сущности то найдём id_reg и выполним процедуру так, как если бы был задан id_reg ----
IF vx_entity != x_empty AND vi_object > 0 THEN 
   SELECT id_reg INTO vi_reg FROM xm.t_file_collection WHERE id_entity = vi_entity AND id_object = vi_object;
   vi_reg := fn.non_negative(vi_reg);
   IF vi_reg = 0 THEN
     o_error := 60019; x_msg := 'Failed to find attachments of the specified object';
     o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);
   RETURN; END IF;
END IF;


IF vi_reg > 0 AND NOT EXISTS(SELECT * FROM xm.t_file_collection WHERE id_reg = vi_reg) THEN
    o_error := 60019; x_msg := 'Failed to find attachments of the specified object';
    o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);
RETURN; END IF;


IF vi_reg > 0 THEN
  select id_collection, id_object, id_entity INTO x_id_collection, vi_object, vi_entity FROM xm.t_file_collection WHERE id_reg = vi_reg;
  x_id_collection := COALESCE(x_id_collection, 0);
END IF;


IF vi_reg > 0 AND x_id_collection < 1 THEN
  o_error := 60019; x_msg := 'Failed to find attachments of the specified object';
  o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);
END IF;
/* ======================================================================================================================= */



/* ======================================================================================================================= */
IF vi_reg > 0 THEN

  open cur_attachment(x_id_collection); loop
  
    fetch cur_attachment into x_rec; exit when not found;
  
    x_id_file       := x_rec.id_file;
    x_id_attachment := x_rec.id_attachment;
  
    DELETE FROM xm.t_file_attachment  WHERE id_attachment = x_id_attachment;
  
    IF fb.file_is_abandoned(x_id_file) THEN
      UPDATE xm.t_file_data SET f_data = 'abc'::BYTEA WHERE id_file > 0 and id_file = x_id_file;
      DELETE FROM xm.t_file_data  WHERE id_file > 0 and id_file = x_id_file;
    END IF;
  
  end loop; close cur_attachment;
  

  IF NOT EXISTS(select * from xm.t_file_attachment where id_collection = x_id_collection) THEN
    DELETE FROM xm.t_file_collection where id_collection = x_id_collection;
  END IF;

  o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);

RETURN; END IF;
/* ======================================================================================================================= */






vi_attachment := COALESCE(vi_attachment, 0);

IF vi_attachment > 0 THEN
  select id_file, id_collection into x_id_file, x_id_collection from xm.t_file_attachment where id_attachment = vi_attachment;
END IF;

x_id_file        := COALESCE(x_id_file,       0);
x_id_collection  := COALESCE(x_id_collection, 0);

DELETE FROM xm.t_file_attachment  WHERE id_attachment = vi_attachment;

IF fb.file_is_abandoned(x_id_file) THEN
  UPDATE      xm.t_file_data  SET f_data = 'abc'::BYTEA WHERE id_file > 0 and id_file = x_id_file;
  DELETE FROM xm.t_file_data                            WHERE id_file > 0 and id_file = x_id_file;
END IF;

IF NOT EXISTS(select * from xm.t_file_attachment where id_collection = x_id_collection) THEN
   DELETE FROM xm.t_file_collection where id_collection = x_id_collection;
END IF;


o_res   := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req);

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