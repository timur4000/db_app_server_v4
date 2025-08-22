CREATE PROCEDURE xm.procedure_save_person_name_for_event_log(IN vi_person integer, IN vi_resp integer, IN vx_login text, INOUT vi_person_event integer)
    LANGUAGE plpgsql
    AS $$
DECLARE

 x_msg                 TEXT := '';

 x_id_person           INTEGER;

 b_service_account     BOOLEAN;
 b_person_name_exists  BOOLEAN;

BEGIN ---- Данная процедура сохранит имя пользователя (актуальное на данный момент) в специальной таблице которая связана с журналом событий ----

/* =================================================================================================================================================== */

IF vi_person < 1 THEN  ---- Никакая учётная запись не задана. Эта запись в журнал событий не имеет привязки к учётной записи ---- 
  SELECT id_person_event INTO vi_person_event FROM xm.h_event_person WHERE id_person = 0;
  IF vi_person_event IS NULL THEN
     INSERT INTO xm.h_event_person (id_person) VALUES (0) RETURNING  id_person_event INTO vi_person_event;
  END IF;
RETURN; END IF;  


IF vi_resp > 0 THEN
   x_id_person = vi_resp;   b_service_account := TRUE;
ELSE
   x_id_person = vi_person; b_service_account := FALSE;
END IF;


   /*

   Нужно найти максимальное значение id_person_event
   для которого выполняется следующее условие:
   Отсутствуют несовпадения по имени, фамилии и логину пользователя

   */

    vi_person_event := xm.function_get_id_person_for_event_log( vi_person,vx_login );

    b_person_name_exists := (vi_person_event > 0); ---- Найдена персона в xm.h_event_person_txt причём полное имя и логин совпадает с уже имеющимся ----

    IF (b_person_name_exists = FALSE)  THEN
   
      ---- Сюда мы запишем ID персоны, которую нам передали ----
      INSERT INTO xm.h_event_person (id_person) VALUES (vi_person) RETURNING id_person_event INTO vi_person_event;

      ---- Но текст имени будет в зависимости от того, это служебная учётная запись или нет ----
      INSERT INTO xm.h_event_person_txt ( id_person_event,     id_lang,    person_sn,    person_fn,    person_pn, f_login  )
      SELECT       vi_person_event , a1."IdLanguage", a1."SurName", a1."FirstName", a1."Patronymic", vx_login
      FROM          xm.rs_one_person_name_for_event_log(x_id_person, null) a1
      ON CONFLICT DO NOTHING;

      IF (vi_person_event > 999) AND ((vi_person_event % 1000) = 0) THEN

              DELETE FROM xm.h_event_person_txt t1
                USING ---- Удаляем из таблицы xm.h_event_person_txt те записи, на которые не ссылается ни одна запись в журнале событий ----
                  (
                    SELECT t1.id_person_event
                    FROM xm.h_event_person_txt t1
                    LEFT JOIN xm.h_event t2 ON t1.id_person_event = t2.id_person_event
                    WHERE t2.id_person_event IS NULL
                  ) AS query2
              WHERE t1.id_person_event = query2.id_person_event;

      END IF;
    
    END IF;
  
/* =================================================================================================================================================== */

EXCEPTION  WHEN OTHERS THEN GET STACKED DIAGNOSTICS x_msg = MESSAGE_TEXT;
        
END
$$;