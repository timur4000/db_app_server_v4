CREATE TABLE xm.k_measure_sep (
    id_measure integer NOT NULL
);
 
ALTER TABLE ONLY xm.k_measure_sep
    ADD CONSTRAINT pk_measure_sep PRIMARY KEY (id_measure);
 
ALTER TABLE ONLY xm.k_measure_sep
    ADD CONSTRAINT fk_measure_sep_id_measure_fkey FOREIGN KEY (id_measure) REFERENCES xc.c_measure(id_object);