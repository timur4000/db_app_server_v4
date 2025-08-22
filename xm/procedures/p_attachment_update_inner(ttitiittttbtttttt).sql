CREATE PROCEDURE xm.p_attachment_update_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_attachment bigint, IN vx_code_group text, IN vx_name_group text, IN vx_name_file text, IN vx_note text, IN vx_desc text, IN vx_data_file text)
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
 x_id_event    BIGINT   := 0;
 x_proc        TEXT         := 'xm.p_attachment_update_inner';
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT; 

 b_access BOOLEAN; x_id_collection BIGINT; x_id_file BIGINT; z_data_file BYTEA; x_rows BIGINT;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

vi_attachment    := xm.f_json_int8  ('IdAttachment',   v_req);

vx_code_group    := xm.f_json_text  ('CodeGroup',         v_req);
vx_name_group    := xm.f_json_text  ('NameGroup',         v_req);
vx_name_file     := xm.f_json_text  ('NameFile',          v_req);
vx_note          := xm.f_json_text  ('NoteAttachment',    v_req);
vx_desc          := xm.f_json_text  ('DescAttachment',    v_req);

vx_data_file     := xm.f_json_text  ('DataFile',          v_req); ---- Менять содержимое файла можно только для файлов типа PLAIN TEXT ----


if (b_access = false) then
  o_error  := 60009; x_msg := 'You do not have permission to perform this action';  x_com    := 'You do not have permission to update attachment properties';
  o_res    := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);
RETURN; end if;


select id_file, id_collection into x_id_file, x_id_collection from xm.t_file_attachment where id_attachment = vi_attachment;

if not exists(select * from xm.t_file_attachment where id_attachment = vi_attachment) then
  o_error := 60001; x_msg = 'Object is not found';
  o_res   := xm.f_return_code(o_error, vi_attachment, 0,x_msg, x_note, v_req);
return; end if;


insert into xm.t_file_attachment_txt (id_attachment, id_lang, f_group, f_desc, f_note) 
values (vi_attachment, i_lang, vx_name_group, vx_desc, vx_note) 
ON CONFLICT DO NOTHING;




update xm.t_file_attachment_txt SET f_desc  = vx_desc       WHERE id_lang = i_lang AND id_attachment = vi_attachment AND f_desc  != vx_desc;
update xm.t_file_attachment_txt SET f_note  = vx_note       WHERE id_lang = i_lang AND id_attachment = vi_attachment AND f_note  != vx_note;

update xm.t_file_attachment_txt SET f_group = vx_name_group WHERE id_lang = i_lang AND id_attachment = vi_attachment AND f_group != vx_name_group;
GET DIAGNOSTICS x_rows = ROW_COUNT;

IF x_rows > 0 THEN ---- Название группы изменено. Нужно обновить название группы для всех вложений объекта, у которых та же группа ----
 
  SELECT f_group INTO x_note FROM xm.t_file_attachment WHERE id_collection = x_id_collection AND id_attachment = vi_attachment;
  
  x_note := fx.not_null(x_note);
  
  IF x_note != x_empty THEN
  
  UPDATE xm.t_file_attachment_txt t1 ---- Изменить название группы (НЕ КОД!) для всех вложений объекта у которых тот же самый КОД ГРУППЫ ---- 
  SET  f_group = vx_name_group
  FROM 
    (
      select a1.id_attachment 
      from xm.t_file_attachment a1     
      where  a1.id_collection = x_id_collection AND a1.f_group = x_note  
    ) t2

  WHERE t1.id_lang = i_lang AND t1.id_attachment != vi_attachment AND t1.id_attachment = t2.id_attachment;

  END IF;

END IF;





if (length(vx_name_file) > 0) then
  update xm.t_file_attachment set f_name = vx_name_file where id_attachment = vi_attachment and f_name != vx_name_file;
end if;

update xm.t_file_attachment set f_group = vx_code_group where id_attachment = vi_attachment and f_group != vx_code_group;


select id_file into x_id_file from xm.t_file_attachment where id_attachment = vi_attachment and id_type = fn.file_type_text();
x_id_file := COALESCE(x_id_file, 0);


if x_id_file > 0 then
  z_data_file := decode(vx_data_file, 'base64')::bytea;
  update xm.t_file_data set f_data = z_data_file, f_length = LENGTH(z_data_file) where id_file = x_id_file and f_data != z_data_file;
  z_data_file := null;
end if;


call xm.p_attachment_select_inner
(
    o_list      := o_list,
    o_res       := o_res,
    o_error     := o_error,
    v_info      := v_info,
    i_invoker   := i_invoker,
    i_lang      := i_lang,
    v_lang      := v_lang,
    v_key       := v_key,
    v_req       := v_req,
    v_code      := v_code,
  
    vi_file        := 0,
    vi_attachment  := vi_attachment,
    vi_collection  := 0,
    vi_object      := 0,
  
    vx_entity      := x_empty,
    vi_file_type   := 0,
    vx_code_type   := x_empty,
    vx_code_group  := x_empty,
    vx_hash        := x_empty,
    vi_limit       := 0,
    vi_offset      := 0,
    vb_count       := false
);

o_res := xm.f_return_code(o_error, 0, 0, x_msg, x_note, v_req, x_pak, x_com);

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