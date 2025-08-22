CREATE FUNCTION hr.f_view_antenna(v_date date) RETURNS SETOF hr.k_antenna
    LANGUAGE sql
    AS $_$
SELECT * FROM hr.k_antenna WHERE DATE(d_row) = $1
$_$;