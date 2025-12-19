-- Phase7_auditing.sql
-- Placeholder auditing scripts: audit tables and sample audit procedures
-- Phase7_auditing.sql
-- Audit utility: insert entries into audit_log (table is created in create.sql)

CREATE OR REPLACE PROCEDURE log_audit(
	p_table_name IN VARCHAR2,
	p_operation  IN VARCHAR2,
	p_record_id  IN NUMBER DEFAULT NULL,
	p_old_values IN CLOB DEFAULT NULL,
	p_new_values IN CLOB DEFAULT NULL,
	p_ip_address IN VARCHAR2 DEFAULT NULL
) AS
BEGIN
	INSERT INTO audit_log(
		table_name, operation, record_id, changed_by, changed_at, old_values, new_values, ip_address
	) VALUES (
		p_table_name, p_operation, p_record_id, USER, SYSTIMESTAMP, p_old_values, p_new_values, p_ip_address
	);
	COMMIT;
EXCEPTION WHEN OTHERS THEN
	NULL; -- best-effort auditing; do not block business transactions
END log_audit;
/
