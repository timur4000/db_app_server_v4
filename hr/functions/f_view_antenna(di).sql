CREATE FUNCTION hr.f_view_antenna(v_date date, v_id_person integer) RETURNS SETOF hr.k_antenna
    LANGUAGE sql
    AS $$
SELECT * FROM hr.k_antenna WHERE DATE(d_row) = v_date AND id_person = v_id_person
$$;