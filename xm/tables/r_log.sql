CREATE TABLE xm.r_log (
    id_row bigint NOT NULL,
    id_rfid_tag bigint NOT NULL,
    code_antenna integer NOT NULL,
    id_reg_type integer NOT NULL,
    d_row timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);
 
ALTER TABLE xm.r_log ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.r_log_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.r_log
    ADD CONSTRAINT r_log_pkey PRIMARY KEY (id_row);
 
CREATE INDEX idx_r_log_d_row ON xm.r_log USING btree (d_row);
 
ALTER TABLE ONLY xm.r_log
    ADD CONSTRAINT r_log_id_reg_type_fkey FOREIGN KEY (id_reg_type) REFERENCES xc.c_type_registrar(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.r_log
    ADD CONSTRAINT r_log_id_rfid_tag_fkey FOREIGN KEY (id_rfid_tag) REFERENCES xm.r_main(id_rfid_tag) ON DELETE CASCADE;