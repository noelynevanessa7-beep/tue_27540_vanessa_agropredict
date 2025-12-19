-- Phase6_cursors.sql
-- Phase6_cursors.sql
-- Procedure that demonstrates cursor-based processing of recent soil samples.

CREATE OR REPLACE PROCEDURE process_recent_soil_samples AS
	CURSOR c_samples IS
		SELECT sample_id, field_id, ph, sample_date
		FROM soil_samples
		WHERE sample_date > SYSDATE - 30
		ORDER BY sample_date DESC;

	v_detail VARCHAR2(4000);
BEGIN
	FOR r IN c_samples LOOP
		v_detail := 'Processed sample_id=' || r.sample_id || ', field_id=' || r.field_id || ', ph=' || NVL(TO_CHAR(r.ph),'NULL');
		INSERT INTO audit_log(table_name, operation, record_id, changed_by, changed_at, new_values)
			VALUES('SOIL_SAMPLES','PROCESS',r.sample_id,USER,SYSTIMESTAMP,v_detail);
	END LOOP;
	COMMIT;
END process_recent_soil_samples;
/
