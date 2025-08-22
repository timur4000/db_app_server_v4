CREATE TABLE hr.k_registration (
    id_row bigint NOT NULL,
    d_row timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    id_person integer NOT NULL,
    id_antenna integer NOT NULL,
    rfid_tag text DEFAULT ''::text NOT NULL,
    result_json text DEFAULT ''::text NOT NULL
);
 
ALTER TABLE ONLY hr.k_registration
    ADD CONSTRAINT k_reg_pkey PRIMARY KEY (id_row);
 
ALTER TABLE ONLY hr.k_registration
    ADD CONSTRAINT k_reg_id_antenna_fkey FOREIGN KEY (id_antenna) REFERENCES xc.c_antenna(id_object);
 
ALTER TABLE ONLY hr.k_registration
    ADD CONSTRAINT k_reg_id_user_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person);