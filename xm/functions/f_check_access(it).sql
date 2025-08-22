CREATE FUNCTION xm.f_check_access(v_id_person integer, v_access_key text) RETURNS integer
    LANGUAGE plpgsql
    AS $$

DECLARE x_id_user INT4 := xm.f_get_id_person(v_id_person, v_access_key);

BEGIN 

/*
 
Функция вернёт: 

- положительное число (id_user) если учётная запись активна;

- число ноль, если такой учётной записи не существует;

- отрицательное число (id_user) * (-1) если данная учётная запись удалена или заблокирована; 


Примечание.
При каждом обращении клиента к HTTP серверу, сервер всегда проверяет статус учётной записи клиента.
Это происходит посредством вызова процедуры xm.p_access_key_verify
Поэтому нет нужды в этой функции, т.е. в дополнительной проверке статуса учётной записи.


*/

   IF x_id_user = 0 THEN
      RETURN x_id_user;
   END IF;

   IF EXISTS(SELECT * FROM xm.h_person WHERE id_person > 0 AND id_person = x_id_user AND id_status = fn.status_active()) THEN
      RETURN x_id_user;
   END IF;

   RETURN ( (-1) * (ABS(x_id_user)) );

END;
$$;