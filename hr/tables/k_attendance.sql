CREATE TABLE hr.k_attendance (
    id_row bigint NOT NULL,
    id_person integer NOT NULL,
    d_event date NOT NULL,
    d_first_enter timestamp(3) without time zone NOT NULL,
    d_last_enter timestamp(3) without time zone NOT NULL,
    d_last_exit timestamp(3) without time zone,
    time_at_work integer DEFAULT 0 NOT NULL,
    time_corrected integer DEFAULT 0 NOT NULL,
    id_antenna_last integer NOT NULL,
    location_at_work integer NOT NULL,
    f_enter integer DEFAULT 0,
    f_exit integer DEFAULT 0
);
 
ALTER TABLE hr.k_attendance ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME hr.k_attendance_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY hr.k_attendance
    ADD CONSTRAINT k_attendance_index_user_and_date UNIQUE (id_person, d_event);
 
ALTER TABLE ONLY hr.k_attendance
    ADD CONSTRAINT k_attendance_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY hr.k_attendance
    ADD CONSTRAINT k_attendance_id_user_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person);