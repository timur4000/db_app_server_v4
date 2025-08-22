CREATE PROCEDURE xm.p_user_delete_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_person integer, IN vi_reg bigint, IN soft_delete_only boolean, IN soft_delete_first boolean)
    LANGUAGE plpgsql
    AS $$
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

 x_id_event    BIGINT   := 0;
 x_proc        TEXT         := 'xm.p_user_delete_inner'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

 vi_entity     INT4;  
 vx_entity     TEXT := cx.entity_person(); b_access BOOLEAN;
  
 x_id_reg      BIGINT; 
 b_flag        BOOLEAN; 

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

b_access := ro.is_hr_chief(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_deputy (i_invoker);    

IF b_access = false THEN
  o_error := 60049; x_msg := 'You do not have permission to delete user accounts';
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;


vi_person := xm.f_get_id_person (vi_person, vi_reg);

IF vi_person < 1 THEN
  o_error := 60019; x_msg := 'Could not find the person by the ID you specified';
  o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
return; end if;

IF EXISTS (select * from xm.h_person where id_person = vi_person AND f_login = xn.text_sys_builtin_administrator()) THEN
  o_error := 60052; x_msg := 'It is forbidden to delete a system account';
  o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
return; end if;


IF EXISTS (select * from xm.h_person where id_resp = vi_person and id_resp > 0) THEN
  o_error := 60052;
  x_msg   := 'You cannot delete a user account if that user is responsible for one or more service accounts';
  x_note  := 'If you want to delete a specified user account then you should first select another responsible person for all of their service accounts';
  o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
return; end if;


call xm.p_user_select_inner ---- Выбираем персону которую намеревается удалить пользователь ----
(
    o_list    := o_list,
    o_res     := o_res,
    o_error   := o_error,
    v_info    := v_info,
    i_invoker := i_invoker,
    i_lang    := i_lang,
    v_lang    := v_lang,
    v_key     := v_key,
    v_req     := x_req,
    v_code    := v_code,
    vi_person := vi_person
);


IF soft_delete_only THEN ---- Следует изменить статус объекта на "Удалён" если текущий статус отличается от статуса "Удалён" ---- 

    IF EXISTS(select * from xm.h_person where id_person = vi_person and id_status = cn.status_deleted()) THEN
      o_error := 60052;
      x_msg   := 'The object you specified is already in "deleted" status';
      x_note  := 'The operation to delete the object was not performed';
      o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
    return; end if;
  
    UPDATE xm.h_person SET id_status = cn.status_deleted() where id_person = vi_person;
      o_error := 0;
      o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
    RETURN;
    
END IF;



IF soft_delete_first THEN ---- Следует изменить статус объекта на "Удалён" если текущий статус отличается от статуса "Удалён" ---- 

  IF EXISTS ( select * from xm.h_person where id_person = vi_person and id_status != cn.status_deleted() ) THEN
    UPDATE xm.h_person SET id_status = cn.status_deleted() where id_person = vi_person;
    o_error := 0;
    o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);
  return; end if;
  
END IF;



SELECT id_entity INTO vi_entity FROM xm.a_entity WHERE f_code = vx_entity;











---- Проверка на наличие вложений ----
IF EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = vi_person) THEN

  call xm.p_attachment_delete_inner ---- Пришло время удалить все вложения данной персоны ----
  (
      o_list    := x_pak,
      o_res     := o_res,
      o_error   := o_error,
      v_info    := v_info,
      i_invoker := i_invoker,
      i_lang    := i_lang,
      v_lang    := v_lang,
      v_key     := v_key,
      v_req     := v_req,
      v_code    := v_code,

      vi_attachment := 0,
      vi_reg        := 0,
      vx_entity     := vx_entity,
      vi_object     := vi_person
  );

  IF (o_error != 0) OR EXISTS(select * from xm.v_attachment_v2 where code_entity = vx_entity AND id_object = vi_person) THEN
    o_error := 60001; x_msg := 'Failed to delete attachments of the specified user account';
    o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req);
  return; end if;
  
END IF;

DELETE FROM xm.t_text_prop   WHERE id_entity = vi_entity AND id_object = vi_person;

DELETE FROM xm.h_person 
  WHERE id_person = vi_person AND id_person > 0 AND f_login != xn.text_sys_builtin_administrator()
    RETURNING id_reg into x_id_reg;

b_flag := xm.f_register_id_object_after_deleting(x_id_reg, 0, cx.entity_person(), vi_person, TRUE);




o_error := 0;
  
o_res   := xm.f_return_code(o_error, vi_person, 0,x_msg, x_note, v_req, x_pak);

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
$$;