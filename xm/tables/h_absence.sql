CREATE TABLE xm.h_absence (
    id_row bigint NOT NULL,
    id_person integer NOT NULL,
    id_invoker integer NOT NULL,
    id_absence integer DEFAULT 0 NOT NULL,
    id_reg bigint NOT NULL,
    d_start timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    d_end timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    d_create timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT check_absence_id_reg_must_be_greater_than_zero CHECK ((id_reg > 0)),
    CONSTRAINT h_absence_id_person_check CHECK ((id_person > 0))
);
 
ALTER TABLE xm.h_absence ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.h_absence_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.h_absence
    ADD CONSTRAINT h_absence_id_reg_key UNIQUE (id_reg);
 
ALTER TABLE ONLY xm.h_absence
    ADD CONSTRAINT h_absence_pkey PRIMARY KEY (id_row);
 
CREATE INDEX index_user_absence_date_end ON xm.h_absence USING btree (d_end);
 
CREATE INDEX index_user_absence_date_start ON xm.h_absence USING btree (d_start);
 
CREATE INDEX index_user_absence_id_absence ON xm.h_absence USING btree (id_absence);
 
CREATE INDEX index_user_absence_id_person ON xm.h_absence USING btree (id_person);
 
ALTER TABLE ONLY xm.h_absence
    ADD CONSTRAINT h_absence_id_absence_fkey FOREIGN KEY (id_absence) REFERENCES xc.c_absence(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.h_absence
    ADD CONSTRAINT h_absence_id_invoker_fkey FOREIGN KEY (id_invoker) REFERENCES xm.h_person(id_person);
 
ALTER TABLE ONLY xm.h_absence
    ADD CONSTRAINT h_absence_id_person_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person) ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.h_absence
    ADD CONSTRAINT h_absence_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;