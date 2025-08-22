CREATE TABLE wms.h_event (
    id_event bigint NOT NULL,
    id_location integer DEFAULT 0 NOT NULL
);
 
ALTER TABLE ONLY wms.h_event
    ADD CONSTRAINT h_event_pkey PRIMARY KEY (id_event);
 
CREATE INDEX index_wms_event_location ON wms.h_event USING btree (id_location);
 
ALTER TABLE ONLY wms.h_event
    ADD CONSTRAINT h_event_id_event_fkey FOREIGN KEY (id_event) REFERENCES xm.h_event(id_event) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.h_event
    ADD CONSTRAINT h_event_id_location_fkey FOREIGN KEY (id_location) REFERENCES xc.c_location(id_object) ON UPDATE CASCADE ON DELETE CASCADE;