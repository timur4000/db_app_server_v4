CREATE PROCEDURE xm.p_attachment_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_file bigint, IN vi_attachment bigint, IN vi_collection bigint, IN vi_object bigint, IN vx_entity text, IN vi_file_type integer, IN vx_code_type text, IN vx_code_group text, IN vx_hash text, IN vi_limit integer, IN vi_offset integer, IN vb_count boolean)
    LANGUAGE plpgsql
    AS $$
DECLARE

  x_msg	          TEXT := '';
  x_exc		        TEXT := '';
  x_pak           TEXT := '';
  x_com           TEXT := '';
  x_note		      TEXT := '';
  x_table	        TEXT := '';
  x_state         TEXT := '';
  x_empty         TEXT := '';
  x_id_event      BIGINT   := 0;
  x_proc          TEXT     := 'xm.p_attachment_select_inner';
  d_current       TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

  z_count         BIGINT;
  b_access        BOOLEAN;
  vi_entity       INTEGER; 
  b_throw_exc     BOOLEAN;

BEGIN
  
/* =================================================================================================================================================== */

CALL xm.p_user_check(i_invoker, v_key, v_req, v_lang, i_lang, o_error, o_res, b_access); IF b_access = false THEN RETURN; END IF;

IF vi_limit  < 1 THEN vi_limit  := 1000;   END IF;
IF vi_offset < 0 THEN vi_offset := 0;      END IF;


IF (vi_file < 1) AND (vi_attachment > 0) THEN ---- Попробуем найти файл по ID Attachment ----
  
  SELECT id_file INTO vi_file FROM xm.t_file_attachment WHERE id_attachment = vi_attachment;
  
  IF ( vi_file IS NULL ) THEN ---- Клиент предоставил ID Attachment, но значение этого аргумента некорректно ----
    o_error := 60041; x_msg := 'Could not find the file by specified attachment identifier';
    o_res := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
  RETURN; END IF;
  
END IF;




b_throw_exc  := (vi_file < 1) AND (vi_attachment < 1);

---- Допускается указание несуществующего кода сущности если в аргументе задан идентификатор файла или ID attachment ----
vi_entity  := xm.f_get_id_entity(vx_entity, b_throw_exc);

IF vx_code_type != x_empty THEN
  SELECT id_object INTO vi_file_type FROM xc.c_file where f_code ilike vx_code_type ORDER BY id_object LIMIT 1;
  vi_file_type := fn.not_null(vi_file_type);
END IF;

/* Здесь необходимо определить, к какому именно объекту относится выбираемый attachment и определить полномочия */

b_access := ro.is_auditor(i_invoker) OR ro.is_sec_admin(i_invoker) OR ro.is_admin_or_deputy (i_invoker);

if vx_entity = cx.entity_person() and b_access = FALSE THEN
   b_access := ro.is_hr_manager(i_invoker, fn.int8_to_int4(vi_object) );
END IF;


IF b_access = false THEN
  o_error := 60049; x_msg := 'You have no permission to browse a list of attachments';
  o_res := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_req);
RETURN; END IF;





-------------------------------------------------------------------------------------------------------------------------------------------------
---- Если клиент указал значение IdFile это значит что требуется получить содержимое одного файла. Остальные аргументы при этом игнорируются ----
-------------------------------------------------------------------------------------------------------------------------------------------------
if (vi_file > 0) and exists(select * from xm.t_file_data where id_file = vi_file) then
  select encode(f_data, 'base64'), f_hash into x_msg, x_note from xm.t_file_data where id_file = vi_file;
  o_res := xm.f_return_code(o_error, vi_file, 0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;

if (vi_file > 0) then
  o_error := 60001;  x_msg := 'File not found';
  o_res   := xm.f_return_code(o_error, vi_file, 0, x_msg, x_note, v_req, x_pak, x_com);
return; end if;
-------------------------------------------------------------------------------------------------------------------------------------------------











o_list := json_agg(query1) FROM
(

SELECT inner_query_attachment.* FROM
(
SELECT
a1.id_collection AS "IdCollection",
a1.id_attachment AS "IdAttachment",
a1.id_file       AS "IdFile",
a1.id_type       AS "IdType",
a1.id_object     AS "IdObject",
a1.code_entity   AS "CodeEntity",

b1.f_length      AS "LengthFile",
b1.d_create      AS "DateAttachment",
b1.f_hash        AS "HashFile",
a1.f_ext         AS "ExtFile",
a1.f_group       AS "CodeGroup",

COALESCE (t1.f_group, a1.f_group) AS "NameGroup",
COALESCE (t1.f_note,  x_empty)    AS "NoteAttachment",
COALESCE (t1.f_desc,  x_empty)    AS "DescAttachment",

a1.f_name        AS "NameFile",
c1.f_code        AS "CodeType",
c1.f_name        AS "NameType",

a1.code_entity         || '-' || 
a1.id_collection::TEXT || '-' ||
a1.id_object::TEXT     || '-' || 
a1.f_group             || '-' || ---- code of a group ----
c1.f_code              || '-' || ---- code of a file type ----
(fx.date_to_string_seconds(b1.d_create))                 || '-' ||
RIGHT( (b1.f_length::BIGINT + 1000000000::BIGINT)::TEXT, 9)      || '-' ||
a1.id_attachment::TEXT                                           || '-' ||
a1.id_file::TEXT                         
  
as "Rank",

---- Содержимое файла в этом запросе мы не показываем (за исключением файлов типа "текст"), достаём только метаинформацию или текстовые данные ----
CASE WHEN  a1.id_type = fn.file_type_text()  THEN  convert_from ( b1.f_data, 'UTF8'::TEXT ) ELSE  x_empty END AS "DataFile"

FROM

  xm.v_attachment_v1 a1

  INNER JOIN xm.t_file_data b1 ON a1.id_file = b1.id_file
  INNER JOIN xc.rs_file_v1(i_lang, v_lang) c1 ON a1.id_type = c1.id_object
  LEFT  JOIN (SELECT * FROM xm.t_file_attachment_txt WHERE id_lang = i_lang) t1 ON a1.id_attachment = t1.id_attachment

WHERE

xm.f_where(a1.id_attachment, vi_attachment)

AND

xm.f_where(a1.id_collection, vi_collection)

AND

xm.f_where(a1.id_object, vi_object)

AND

xm.f_where(a1.id_type, vi_file_type)

AND

xm.f_where(b1.f_hash, vx_hash)

AND

xm.f_where(a1.code_entity, vx_entity)

AND

xm.f_where(a1.f_group, vx_code_group)

) inner_query_attachment


ORDER BY inner_query_attachment."Rank" LIMIT vi_limit OFFSET vi_offset
)  query1;






z_count := JSON_ARRAY_LENGTH(o_list::JSON);

IF vb_count THEN
  x_msg   := z_count::TEXT;
  x_note  := 'Number of records = ' || x_msg;
  o_list  := cx.empty_json_collection(); 
END IF;

o_error := 0;

o_res   := xm.f_return_code(o_error, i_invoker, 0, x_msg, x_note, v_req, x_pak, x_com);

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