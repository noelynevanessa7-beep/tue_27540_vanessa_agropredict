-- Phase7_restriction_rule.sql
-- Placeholder for restriction rules (e.g., data access, check constraints enforcement)
-- Phase7_restriction_rule.sql
-- Add or ensure constraint to keep soil sample pH within reasonable bounds
-- Phase VII restriction rules moved to Phase7_triggers.sql
-- The restriction_pkg and triggers (Phase7_triggers.sql) enforce:
--  - Block INSERT/UPDATE/DELETE on weekdays (Mon-Fri)
--  - Block DML on public holidays (if holiday is scheduled in the upcoming month)
-- Keep this file for any additional non-trigger enforcement code (e.g., check constraints)

BEGIN
	EXECUTE IMMEDIATE 'ALTER TABLE soil_samples ADD CONSTRAINT chk_ph CHECK (ph BETWEEN 0 AND 14)';
EXCEPTION
	WHEN OTHERS THEN
		NULL; -- ignore if constraint already exists
END;
/
