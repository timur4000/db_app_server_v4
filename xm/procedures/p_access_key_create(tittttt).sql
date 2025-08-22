CREATE PROCEDURE xm.p_access_key_create(INOUT o_res text, INOUT o_error integer, IN v_info text, IN v_user_login text, IN v_logout_key_old text, IN v_address_server text, IN v_address_client text)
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
 x_access      BOOLEAN  := FALSE;
 x_id_user     INTEGER  := 0;
 x_id_msg      INTEGER  := 0; 
 x_proc        TEXT     := 'xm.p_access_key_create'; 
 d_current     TIMESTAMP(3) := CURRENT_TIMESTAMP; x_e1 TEXT; x_e2 TEXT; x_e3 TEXT; x_t1 TEXT; x_t2 TEXT; x_t3 TEXT; x_t4 TEXT; x_t5 TEXT;

 x_id_status         INTEGER;
 x_access_key        TEXT;
 x_refresh_key       TEXT;
 x_login_key         TEXT;
 x_logout_key        TEXT;
  
 x_check             TEXT    := xm.f_check_server_timezone();  ---- Проверка, правильно ли настроена таймзона сервера БД ----
 x_exp_sec           INTEGER := xn.int4_sys_access_key_lifetime_seconds();

 x_id_resp           INTEGER := 0; 
 x_max_keys          INTEGER := 10; ---- Сколько актуальных ключей доступа разрешается иметь для одной учётной записи ----
 x_default_cc        TEXT    := xn.text_wms_default_currency();
 x_id_event          BIGINT;

 b_flag_sa           BOOLEAN; 
 x_flag_sa           TEXT := ''; 
 x_resp_names        TEXT := '';

 x_roles_list_id     TEXT;
 x_roles_list_codes  TEXT; 
  
 x_id_lang           INTEGER :=  0;  ---- TODO: Возможно эта переменная сможет получить значение из v_info;
 x_code_lang         TEXT    := '';  ---- TODO: Возможно эта переменная сможет получить значение из v_info;
 x_supported_lang    TEXT    := '';  ---- Список кодов используемых в системе языков. Коды перечислены через запятую в порядке приоритета ----

 x_group_1 TEXT := 'DataOnCurrentUserAccount';
 x_group_2 TEXT := 'ResponsibleUserAccount';
 x_group_3 TEXT := 'IdRole';
 x_group_4 TEXT := 'CodeRole';
 x_group_5 TEXT := 'PersonCodes';
 x_group_6 TEXT := 'Access';
 x_group_7 TEXT := 'ChecksumForTextTranslationDictionary';

BEGIN
  
/* =================================================================================================================================================== */

v_user_login := TRIM(v_user_login);

IF ( x_check != '' ) THEN
  x_msg := 'ERROR !!! Server timezone is wrong !!!' ;
  x_note := x_check;
  o_error := 60051;
  o_res   := xm.f_return_code(o_error, 0, 0,x_msg, x_note, v_user_login, x_pak, x_com);
  RETURN;
END IF;

IF NOT EXISTS(select * from xm.h_person WHERE id_person > 0 AND f_login = v_user_login AND LENGTH(f_login) > 0) THEN
  o_error  := 60005; x_msg := 'The user name or password is incorrect';
  o_res    := xm.f_return_code(o_error, 0,0, x_msg, x_note, v_user_login, x_pak, x_com);
RETURN; END IF;

SELECT id_person, id_status, flag_sa INTO x_id_user, x_id_status, b_flag_sa FROM   xm.h_person WHERE  f_login = v_user_login;

IF (x_id_status != fn.status_active()) THEN
  o_error  := 60006;
  o_res    := xm.f_return_code(o_error, 0,0, x_msg, x_note, v_user_login, x_pak, x_com);
RETURN; END IF;


v_address_server := TRIM(v_address_server); v_address_client := TRIM(v_address_client);


---- Удаляем старые токены данного пользователя, которым более 100 суток ----
DELETE FROM xm.sc_access
WHERE
  id_person = x_id_user
  AND
  f_server = v_address_server
  AND
  fn.date_diff('day', d_create, d_current) > 100;

---- Удаляем старые токены всех пользователей, которым более 366 суток ----
DELETE FROM xm.sc_access  WHERE fn.date_diff('day', d_create, d_current) > 366;
---- Удаляем просроченные токены всех пользователей, которым более 100 суток ----
DELETE FROM xm.sc_access  WHERE is_expired != 0 AND fn.date_diff('day', d_create, d_current) > 100;

DELETE FROM xm.sc_refresh WHERE fn.date_diff('day', d_current, d_event) > 100;



---- BEGIN: Проверка - если данный IP адрес заблокирован, то выводим ошибку --------------------------------------------------
  /* 
  TODO:  Здесь нужно сделать проверку на IP-адрес, если адрес заблокирован то не давать ключ доступа клиенту.
  Также, если были неудачные попытки доступа, то надо их сбросить до нуля, если данная попытка доступа является удачной.
  Также следует разработать таблицу xm.sc_allow_list в которой будет список разрешённых адресов клиентов
  (или логинов клиентов,  или список разрешённых серверов), которые никогда не блокируются.
  */
---- END: Проверка - если данный IP адрес заблокирован, то выводим ошибку --------------------------------------------------



IF /* Если клиент уже имеет не менее X актуальных ключей доступа тогда удалим предыдущие и оставим X-1 последних */
  (
    Select COUNT(*) FROM xm.sc_access Where id_person = x_id_user AND is_expired = 0 AND f_server = v_address_server AND f_client = v_address_client
  ) >= x_max_keys
THEN

  DELETE FROM xm.sc_access
    WHERE
    id_person = x_id_user AND is_expired = 0 AND f_server = v_address_server AND f_client = v_address_client
    AND
    id_event <
    (
      Select MIN(id_event) from 
        (
          ---- Находим строки по принципу "X последних ключей данного пользователя" ----
          select id_event FROM xm.sc_access  WHERE id_person = x_id_user AND is_expired = 0 AND f_server = v_address_server AND f_client = v_address_client ORDER BY id_event DESC LIMIT (x_max_keys-1)
        ) subquery
    );

END IF;




---- Попробуем удалить строку с предыдущим старым ключом logout_key если по какой-то причине этого не было сделано в последнем выходе из программы ----
IF EXISTS(SELECT * FROM xm.sc_access  WHERE id_person = x_id_user AND k_logout = v_logout_key_old) THEN
  DELETE FROM xm.sc_access WHERE id_person = x_id_user AND k_logout = v_logout_key_old;
END IF;


x_access_key  := fx.random_code(32);
x_refresh_key := fx.random_code(32);
x_login_key   := fx.random_code(32);
x_logout_key  := fx.random_code(32);


INSERT INTO xm.sc_access
( id_person,   is_expired, k_access,    k_refresh,  k_logout,   f_server,   f_client )
VALUES
  ( x_id_user,  0,         x_access_key, x_refresh_key, x_logout_key, v_address_server, v_address_client );


---- BEGIN: БЛОК сброса несанкционированных попыток доступа ----
---- TODO: Если у данного IP-адреса уже были несанкционированные попытки доступа то здесь мы сбросим счётчик ошибок до нуля ----
---- END:  БЛОК сброса несанкционированных попыток доступа ----




SELECT string_agg(id_role::TEXT, ','::TEXT) INTO x_roles_list_id FROM xm.k_role_person WHERE id_person = x_id_user;
x_roles_list_id := COALESCE(x_roles_list_id, x_empty);

SELECT string_agg(b.f_code::TEXT, ','::TEXT) INTO x_roles_list_codes FROM xm.k_role_person a inner join xc.c_role b ON a.id_role = b.id_object WHERE a.id_person = x_id_user;
x_roles_list_codes := COALESCE(x_roles_list_codes, x_empty);







o_error := 0;
x_msg   := 'Access granted';
o_res   := xm.f_return_code(o_error, x_id_user, 0, x_msg, x_note, v_user_login, x_pak, x_com);







---- Здесь идёт блок подготовки выходной информации для клиента ----

---- [ 1 ] Подготовим данные ТЕКУЩЕЙ УЧЁТНОЙ ЗАПИСИ пользователя (список имён и названий категорий, должностей, отделов  на всех языках) ----
x_pak   := json_agg(x) FROM ( SELECT * FROM xm.rs_one_person_data(x_id_user) ) x;
o_res   := xm.f_return_code_add(o_res, x_pak, 1, 1, 0, x_group_1, 'DataOnCurrentUserAccount', 'Data on the current user account' );

---- [ 2 ] Подготовим данные ОТВЕТСТВЕННОЙ УЧЁТНОЙ ЗАПИСИ пользователя, если таковая имеется (список имён и названий категорий, должностей, отделов  на всех языках) ----

SELECT id_resp INTO x_id_resp FROM xm.h_person WHERE id_person = x_id_user;

x_pak   := cx.empty_json_collection();
IF x_id_resp > 0 AND x_id_resp != x_id_user THEN
  
  x_pak        := json_agg(x) FROM ( SELECT * FROM xm.rs_one_person_data(x_id_resp) ) x;
  
  x_resp_names := json_agg(x) FROM ( SELECT "CodeLanguage", "NameOfPerson"  FROM xm.rs_one_person_data(x_id_resp) ) x;
  
END IF;
o_res   := xm.f_return_code_add(o_res, x_pak, 2, 2, 0, x_group_2, 'ResponsibleUserAccount', 'Data of the account that is responsible for the current account' );



---- [ 3 ] Подготовим данные о ролях пользователя ----

---- Идентификаторы ролей ----
x_pak   := json_agg(x) FROM ( SELECT id_role as "IdRole" FROM xm.k_role_person where id_person = x_id_user ) x;
o_res   := xm.f_return_code_add(o_res, x_pak, 3, 3, 0, x_group_3, 'IdRole', 'Identifiers of user roles' );

---- Коды ролей ----
x_pak   := json_agg(x) FROM ( SELECT r.f_code as "CodeRole" FROM xm.k_role_person a inner join xc.c_role r on a.id_role = r.id_object where id_person = x_id_user ) x;
o_res   := xm.f_return_code_add(o_res, x_pak, 4, 4, 0, x_group_4, 'CodeRole', 'Codes of user roles' );

---- TODO: Неплохо бы ещё сделать вывод названий ролей пользователя ----
---- Хотя клиент потом всё равно загрузит классификаторы и может сам взять из классификатора ролей ----


---- [ 4 ] Идентификаторы и коды пользователя ----

x_pak   := json_agg(x) FROM 
( 
SELECT 
codes.*,
x_roles_list_id    as "ListOfIdRole",
x_roles_list_codes as "ListOfCodeRole"
FROM xm.rs_one_person_codes(x_id_user) codes
) x;
o_res   := xm.f_return_code_add(o_res, x_pak, 5, 5, 0, x_group_5, 'PersonCodes', 'Data on the current user account (identifiers and codes)' );



---- [ 5 ] Список кодов языков поддерживаемых информационной системой (в одной строке через запятую) ----

SELECT  string_agg(query1.f_code, ',') INTO x_supported_lang FROM
  (
    SELECT b.f_code
    from xm.a_lang a
           inner join xc.c_lang b on a.f_code = b.f_code
    WHERE b.id_object > 0
    ORDER
      BY a.f_priority, a.f_rank, b.f_rank, a.f_code
  ) query1;

x_supported_lang := COALESCE( x_supported_lang, 'eng,rus' );





  
---- [ 6 ] Подготовим данные для доступа в информационную систему ----

x_pak   := json_agg(query5) FROM ---- Список пар "ключ-значение" ----
  (
    SELECT           'AccessKey'               as "Key",     x_access_key  as "Value"
    UNION SELECT     'RefreshKey'              as "Key",     x_refresh_key as "Value"
    UNION SELECT     'LoginKey'                as "Key",     x_login_key   as "Value"
    UNION SELECT     'LogoutKey'               as "Key",     x_logout_key  as "Value"

    UNION SELECT     'DatabaseServerTime'      as "Key",     fx.date_to_string_seconds(NOW()::timestamp without time zone)  as "Value"
    UNION SELECT     'DatabaseName'            as "Key",     xn.text_sys_database_name()     as "Value"
    UNION SELECT     'LicenseHolder'           as "Key",     xn.text_sys_license_holder()    as "Value"
    UNION SELECT     'DefaultCurrencyCode'     as "Key",     xn.text_wms_default_currency()  as "Value"
    UNION SELECT     'DatabaseServerTimezone'  as "Key",     xn.text_sys_server_timezone()   as "Value"

    UNION SELECT     'ListOfIdRole'            as "Key",     x_roles_list_id                 as "Value" ---- Список идентификаторов ролей данного пользователя ----
    UNION SELECT     'ListOfCodeRole'          as "Key",     x_roles_list_codes              as "Value" ---- Список кодов ролей данного пользователя ----
    UNION SELECT     'ListOfCodeLang'          as "Key",     x_supported_lang                as "Value" ---- Список кодов языков поддерживаемых информационной системой ----

  ) query5;

o_res   := xm.f_return_code_add(o_res, x_pak, 6, 6, 0, x_group_6, 'Access', 'Data for access to the information system', 'A set of records consisting of key-value pairs' );

---- [ 7 ] Контрольные суммы для словарей содержащих переводы текста ----

x_pak   := json_agg(query6) FROM
 (
   ---- Контрольные суммы для словарей переводов помогут понять клиенту следует ли ему скачать словари с сервера или можно загрузить данные из локального (ранее скачанного) файла ----
   SELECT f_lang as "CodeLang", f_checksum as "Checksum" FROM xm.a_dic_checksum ORDER by f_lang

 ) query6;

o_res   := xm.f_return_code_add(o_res, x_pak, 7, 7, 0, x_group_7, 'Checksum', 'Checksums for dictionaries containing text translations', 'Checksums for dictionaries containing text translations' );















x_logout_key := fx.start_and_end_of_string(x_logout_key, 4);

x_flag_sa := CASE WHEN b_flag_sa THEN 'Service account' ELSE x_empty END;


CALL xm.p_event
(
v_id_person => x_id_user,
v_id_lang   => x_id_lang,
v_id_msg    => 60010,

v_id_log_level => cn.log_level_info(),
v_id_entity    => 0,
v_id_object    => 0,
v_id_reg       => 0::BIGINT,

v_code_entity  => x_empty,
v_code_object  => x_empty,
v_code_lang    => x_code_lang,
v_name_object  => x_empty,
v_desc_object  => x_flag_sa,
v_prop_object  => x_logout_key,
v_text_event   => x_msg, ---- 'The user has received data for access to the information system',
v_note_event   => v_address_server,
v_code_request => v_address_client,

v_request      => x_req,
v_module       => x_proc,

v_state        => x_empty,
v_exc          => x_empty,
v_table        => x_empty,
v_id_event     => x_id_event
);


/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS  x_msg = MESSAGE_TEXT, x_state = RETURNED_SQLSTATE, x_e1 = PG_EXCEPTION_HINT, x_e2 = PG_EXCEPTION_DETAIL,  x_e3 = PG_EXCEPTION_CONTEXT,  x_t1 = SCHEMA_NAME, x_t2 = TABLE_NAME, x_t3 = COLUMN_NAME, x_t4 = PG_DATATYPE_NAME, x_t5 = CONSTRAINT_NAME; x_exc   = x_e3 || ' ' || TRIM( REPLACE ( x_e1 || '; ' || x_e2, '; ;', '') ); x_table = TRIM( REPLACE ( x_t1 || '; ' || x_t2 || '; ' || x_t3 || '; ' || x_t4 || '; ' || x_t5, '; ;', '') );
 
 o_error := xm.f_get_id_msg ( x_msg, 60015, true );

 CALL xm.p_event 
 (
 v_id_person => x_id_user, 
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

 o_res := xm.f_return_code(o_error, x_id_user, x_id_event, x_msg, x_exc, x_req, x_pak, x_com);
 
END
$$;