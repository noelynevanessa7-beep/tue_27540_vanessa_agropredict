-- Phase7_triggers.sql
-- Restriction + auditing enforcement for Phase VII
-- Implements: block INSERT/UPDATE/DELETE on weekdays and on public holidays (upcoming month)

/*
	Package: restriction_pkg
	- enforce_restriction: logs denied attempts and raises error when operation not allowed
	- helper uses queries against public_holidays and checks weekday/weekend
*/
CREATE OR REPLACE PACKAGE restriction_pkg IS
	PROCEDURE enforce_restriction(p_table_name IN VARCHAR2, p_operation IN VARCHAR2, p_record_id IN NUMBER, p_old_values IN CLOB, p_new_values IN CLOB);
END restriction_pkg;
/

CREATE OR REPLACE PACKAGE BODY restriction_pkg IS
	PROCEDURE enforce_restriction(p_table_name IN VARCHAR2, p_operation IN VARCHAR2, p_record_id IN NUMBER, p_old_values IN CLOB, p_new_values IN CLOB) IS
		v_dow VARCHAR2(3);
		v_hol_cnt NUMBER := 0;
	BEGIN
		-- Day-of-week in English three-letter abbreviation
		v_dow := TO_CHAR(SYSDATE,'DY','NLS_DATE_LANGUAGE=ENGLISH');

		-- Check if today is a weekend (SAT/SUN). If not weekend, then weekday block applies
		IF v_dow NOT IN ('SAT','SUN') THEN
			-- Also check if today is a public holiday listed within upcoming month
			SELECT COUNT(*) INTO v_hol_cnt FROM public_holidays ph WHERE TRUNC(ph.holiday_date) = TRUNC(SYSDATE)
				AND ph.holiday_date BETWEEN TRUNC(SYSDATE) AND TRUNC(SYSDATE) + 30;

			-- If weekday or today is a public holiday within upcoming month -> deny
			IF v_hol_cnt > 0 OR v_dow NOT IN ('SAT','SUN') THEN
				-- log denied attempt (best-effort)
				BEGIN
					log_audit(p_table_name, p_operation, p_record_id, p_old_values, p_new_values, NULL);
				EXCEPTION WHEN OTHERS THEN NULL; END;
				RAISE_APPLICATION_ERROR(-20001, 'Operation not allowed: DML is restricted on weekdays and public holidays.');
			END IF;
		END IF;
	END enforce_restriction;
END restriction_pkg;
/

-- Generic BEFORE ROW trigger template for enforcement on sensitive tables
-- For each table we create BEFORE triggers to enforce and AFTER triggers to log successful operations

-- Helper: create enforce triggers for tables: fields, crops, soil_samples, weather, predicted_yields, resource_plan, actual_yields

-- 1) fields
CREATE OR REPLACE TRIGGER trg_fields_block
BEFORE INSERT OR UPDATE OR DELETE ON fields
FOR EACH ROW
BEGIN
	restriction_pkg.enforce_restriction('FIELDS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, NVL(:NEW.field_id, :OLD.field_id), TO_CLOB(NULL), TO_CLOB(NULL));
END trg_fields_block;
/

CREATE OR REPLACE TRIGGER trg_fields_audit
AFTER INSERT OR UPDATE OR DELETE ON fields
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		log_audit('FIELDS','INSERT',:NEW.field_id,NULL,TO_CLOB('name='||:NEW.name));
	ELSIF UPDATING THEN
		log_audit('FIELDS','UPDATE',NVL(:NEW.field_id,:OLD.field_id),TO_CLOB('was='||NVL(:OLD.name,'NULL')),TO_CLOB('now='||NVL(:NEW.name,'NULL')));
	ELSE
		log_audit('FIELDS','DELETE',:OLD.field_id,TO_CLOB('name='||:OLD.name),NULL);
	END IF;
END trg_fields_audit;
/

-- 2) crops
CREATE OR REPLACE TRIGGER trg_crops_block
BEFORE INSERT OR UPDATE OR DELETE ON crops
FOR EACH ROW
BEGIN
	restriction_pkg.enforce_restriction('CROPS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, NVL(:NEW.crop_id, :OLD.crop_id), TO_CLOB(NULL), TO_CLOB(NULL));
END trg_crops_block;
/

CREATE OR REPLACE TRIGGER trg_crops_audit
AFTER INSERT OR UPDATE OR DELETE ON crops
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		log_audit('CROPS','INSERT',:NEW.crop_id,NULL,TO_CLOB('name='||:NEW.name));
	ELSIF UPDATING THEN
		log_audit('CROPS','UPDATE',NVL(:NEW.crop_id,:OLD.crop_id),TO_CLOB('was='||NVL(:OLD.name,'NULL')),TO_CLOB('now='||NVL(:NEW.name,'NULL')));
	ELSE
		log_audit('CROPS','DELETE',:OLD.crop_id,TO_CLOB('name='||:OLD.name),NULL);
	END IF;
END trg_crops_audit;
/

-- 3) soil_samples
CREATE OR REPLACE TRIGGER trg_soil_samples_block
BEFORE INSERT OR UPDATE OR DELETE ON soil_samples
FOR EACH ROW
BEGIN
	restriction_pkg.enforce_restriction('SOIL_SAMPLES', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, NVL(:NEW.sample_id, :OLD.sample_id), TO_CLOB(NULL), TO_CLOB(NULL));
END trg_soil_samples_block;
/

CREATE OR REPLACE TRIGGER trg_soil_samples_audit
AFTER INSERT OR UPDATE OR DELETE ON soil_samples
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		log_audit('SOIL_SAMPLES','INSERT',:NEW.sample_id,NULL,TO_CLOB('ph='||TO_CHAR(:NEW.ph)));
	ELSIF UPDATING THEN
		log_audit('SOIL_SAMPLES','UPDATE',NVL(:NEW.sample_id,:OLD.sample_id),TO_CLOB('was_ph='||TO_CHAR(:OLD.ph)),TO_CLOB('now_ph='||TO_CHAR(:NEW.ph)));
	ELSE
		log_audit('SOIL_SAMPLES','DELETE',:OLD.sample_id,TO_CLOB('ph='||TO_CHAR(:OLD.ph)),NULL);
	END IF;
END trg_soil_samples_audit;
/

-- 4) weather
CREATE OR REPLACE TRIGGER trg_weather_block
BEFORE INSERT OR UPDATE OR DELETE ON weather
FOR EACH ROW
BEGIN
	restriction_pkg.enforce_restriction('WEATHER', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, NVL(:NEW.weather_id, :OLD.weather_id), TO_CLOB(NULL), TO_CLOB(NULL));
END trg_weather_block;
/

CREATE OR REPLACE TRIGGER trg_weather_audit
AFTER INSERT OR UPDATE OR DELETE ON weather
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		log_audit('WEATHER','INSERT',:NEW.weather_id,NULL,TO_CLOB('field_id='||TO_CHAR(:NEW.field_id)||',measure_date='||TO_CHAR(:NEW.measure_date,'YYYY-MM-DD')));
	ELSIF UPDATING THEN
		log_audit('WEATHER','UPDATE',NVL(:NEW.weather_id,:OLD.weather_id),TO_CLOB('was='||TO_CHAR(:OLD.avg_temp_c)),TO_CLOB('now='||TO_CHAR(:NEW.avg_temp_c)));
	ELSE
		log_audit('WEATHER','DELETE',:OLD.weather_id,TO_CLOB('was_field='||TO_CHAR(:OLD.field_id)),NULL);
	END IF;
END trg_weather_audit;
/

-- 5) predicted_yields
CREATE OR REPLACE TRIGGER trg_predicted_yields_block
BEFORE INSERT OR UPDATE OR DELETE ON predicted_yields
FOR EACH ROW
BEGIN
	restriction_pkg.enforce_restriction('PREDICTED_YIELDS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, NVL(:NEW.predicted_id, :OLD.predicted_id), TO_CLOB(NULL), TO_CLOB(NULL));
END trg_predicted_yields_block;
/

CREATE OR REPLACE TRIGGER trg_predicted_yields_audit
AFTER INSERT OR UPDATE OR DELETE ON predicted_yields
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		log_audit('PREDICTED_YIELDS','INSERT',:NEW.predicted_id,NULL,TO_CLOB('predicted_yph='||TO_CHAR(:NEW.predicted_yph)));
	ELSIF UPDATING THEN
		log_audit('PREDICTED_YIELDS','UPDATE',NVL(:NEW.predicted_id,:OLD.predicted_id),TO_CLOB('was='||TO_CHAR(:OLD.predicted_yph)),TO_CLOB('now='||TO_CHAR(:NEW.predicted_yph)));
	ELSE
		log_audit('PREDICTED_YIELDS','DELETE',:OLD.predicted_id,TO_CLOB('was_pred='||TO_CHAR(:OLD.predicted_yph)),NULL);
	END IF;
END trg_predicted_yields_audit;
/

-- 6) resource_plan
CREATE OR REPLACE TRIGGER trg_resource_plan_block
BEFORE INSERT OR UPDATE OR DELETE ON resource_plan
FOR EACH ROW
BEGIN
	restriction_pkg.enforce_restriction('RESOURCE_PLAN', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, NVL(:NEW.plan_id, :OLD.plan_id), TO_CLOB(NULL), TO_CLOB(NULL));
END trg_resource_plan_block;
/

CREATE OR REPLACE TRIGGER trg_resource_plan_audit
AFTER INSERT OR UPDATE OR DELETE ON resource_plan
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		log_audit('RESOURCE_PLAN','INSERT',:NEW.plan_id,NULL,TO_CLOB('plan_date='||TO_CHAR(:NEW.plan_date,'YYYY-MM-DD')));
	ELSIF UPDATING THEN
		log_audit('RESOURCE_PLAN','UPDATE',NVL(:NEW.plan_id,:OLD.plan_id),TO_CLOB('was_date='||TO_CHAR(:OLD.plan_date,'YYYY-MM-DD')),TO_CLOB('now_date='||TO_CHAR(:NEW.plan_date,'YYYY-MM-DD')));
	ELSE
		log_audit('RESOURCE_PLAN','DELETE',:OLD.plan_id,TO_CLOB('was_plan='||TO_CHAR(:OLD.plan_id)),NULL);
	END IF;
END trg_resource_plan_audit;
/

-- 7) actual_yields
CREATE OR REPLACE TRIGGER trg_actual_yields_block
BEFORE INSERT OR UPDATE OR DELETE ON actual_yields
FOR EACH ROW
BEGIN
	restriction_pkg.enforce_restriction('ACTUAL_YIELDS', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, NVL(:NEW.yield_id, :OLD.yield_id), TO_CLOB(NULL), TO_CLOB(NULL));
END trg_actual_yields_block;
/

CREATE OR REPLACE TRIGGER trg_actual_yields_audit
AFTER INSERT OR UPDATE OR DELETE ON actual_yields
FOR EACH ROW
BEGIN
	IF INSERTING THEN
		log_audit('ACTUAL_YIELDS','INSERT',:NEW.yield_id,NULL,TO_CLOB('harvest_date='||TO_CHAR(:NEW.harvest_date,'YYYY-MM-DD')));
	ELSIF UPDATING THEN
		log_audit('ACTUAL_YIELDS','UPDATE',NVL(:NEW.yield_id,:OLD.yield_id),TO_CLOB('was='||TO_CHAR(:OLD.actual_yph)),TO_CLOB('now='||TO_CHAR(:NEW.actual_yph)));
	ELSE
		log_audit('ACTUAL_YIELDS','DELETE',:OLD.yield_id,TO_CLOB('was_yield='||TO_CHAR(:OLD.actual_yph)),NULL);
	END IF;
END trg_actual_yields_audit;
/
