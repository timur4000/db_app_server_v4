CREATE TABLE xm.k_permissions_wms (
    id_row bigint NOT NULL,
    id_status integer DEFAULT 0 NOT NULL,
    id_invoker integer DEFAULT 0 NOT NULL,
    id_person integer NOT NULL,
    id_location integer NOT NULL,
    id_permission integer NOT NULL,
    CONSTRAINT k_permissions_wms_id_location_check CHECK ((id_location > 0)),
    CONSTRAINT k_permissions_wms_id_permission_check CHECK ((id_permission > 0)),
    CONSTRAINT k_permissions_wms_id_person_check CHECK ((id_person > 0)),
    CONSTRAINT k_permissions_wms_id_person_check1 CHECK ((id_person > 0))
);
 
ALTER TABLE xm.k_permissions_wms ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.k_permissions_wms_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.k_permissions_wms
    ADD CONSTRAINT k_permissions_wms_pkey PRIMARY KEY (id_row);
 
CREATE INDEX idx_k_permissions_wms_id_location ON xm.k_permissions_wms USING btree (id_location);
 
CREATE INDEX idx_k_permissions_wms_id_permission ON xm.k_permissions_wms USING btree (id_permission);
 
CREATE INDEX idx_k_permissions_wms_id_person ON xm.k_permissions_wms USING btree (id_person);
 
CREATE UNIQUE INDEX uq_k_permissions_wms_1 ON xm.k_permissions_wms USING btree (id_person, id_location, id_permission);
 
ALTER TABLE ONLY xm.k_permissions_wms
    ADD CONSTRAINT k_permissions_wms_id_invoker_fkey FOREIGN KEY (id_invoker) REFERENCES xm.h_person(id_person) ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.k_permissions_wms
    ADD CONSTRAINT k_permissions_wms_id_location_fkey FOREIGN KEY (id_location) REFERENCES xc.c_location(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.k_permissions_wms
    ADD CONSTRAINT k_permissions_wms_id_permission_fkey FOREIGN KEY (id_permission) REFERENCES xc.c_permission(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.k_permissions_wms
    ADD CONSTRAINT k_permissions_wms_id_person_fkey FOREIGN KEY (id_person) REFERENCES xm.h_person(id_person) ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.k_permissions_wms
    ADD CONSTRAINT k_permissions_wms_id_status_fkey FOREIGN KEY (id_status) REFERENCES xm.a_status(id_object);