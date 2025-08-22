CREATE TABLE hr.k_antenna (
    id_row bigint NOT NULL,
    id_row_prev bigint DEFAULT 0 NOT NULL,
    d_row timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    d_row_prev timestamp(3) without time zone DEFAULT CURRENT_DATE NOT NULL,
    id_person integer NOT NULL,
    id_antenna integer NOT NULL,
    id_invoker integer NOT NULL,
    time_at_work integer DEFAULT 0 NOT NULL,
    time_corrected integer DEFAULT 0 NOT NULL
);
 
ALTER TABLE hr.k_antenna ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME hr.k_antenna_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY hr.k_antenna
    ADD CONSTRAINT k_antenna_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY hr.k_antenna
    ADD CONSTRAINT k_antenna_id_antenna_fkey FOREIGN KEY (id_antenna) REFERENCES xc.c_antenna(id_object);
 
ALTER TABLE ONLY hr.k_antenna
    ADD CONSTRAINT k_antenna_id_person_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person);
 
ALTER TABLE ONLY hr.k_antenna
    ADD CONSTRAINT k_antenna_id_person_invoker_fkey FOREIGN KEY (id_invoker) REFERENCES xm.h_person(id_person);