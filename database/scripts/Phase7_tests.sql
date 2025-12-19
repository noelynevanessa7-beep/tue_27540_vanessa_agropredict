-- Phase7_tests.sql
-- Automated test script for Phase VII restriction rules and auditing
-- Usage: run in a development environment. The script will:
--  1) Insert a test public holiday for today (so DML should be blocked)
--  2) Attempt an INSERT into `fields` and capture whether it was allowed or denied
--  3) Clean up test data

SET SERVEROUTPUT ON

PROMPT === Phase VII restriction test starting ===

BEGIN
  -- ensure a test holiday exists for today
  BEGIN
    INSERT INTO public_holidays(holiday_date, description) VALUES (TRUNC(SYSDATE), 'PHASE7_TEST_HOLIDAY');
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Inserted test holiday for today.');
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Could not insert test holiday (may already exist).');
    ROLLBACK;
  END;

  -- Attempt a blocked INSERT (expected to fail when restriction is active)
  BEGIN
    INSERT INTO fields(name, area_ha, location, soil_type) VALUES ('PHASE7_TEST_FIELD', 1.0, 'TEST_LOC', 'Loam');
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('TEST INSERT: SUCCEEDED (unexpected if restriction active)');
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('TEST INSERT: FAILED as expected. Error: ' || SQLERRM);
  END;

  -- Inspect audit_log for the test entry
  DBMS_OUTPUT.PUT_LINE('You can now query audit_log to inspect logged denied attempts:');
  DBMS_OUTPUT.PUT_LINE('  SELECT * FROM audit_log WHERE table_name = ''FIELDS'' AND changed_at > SYSTIMESTAMP - INTERVAL ''1'' HOUR;');

  -- Cleanup: remove test field if it was created
  BEGIN
    DELETE FROM fields WHERE name = 'PHASE7_TEST_FIELD';
    DELETE FROM public_holidays WHERE description = 'PHASE7_TEST_HOLIDAY';
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Cleanup complete.');
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('Cleanup failed: ' || SQLERRM);
    ROLLBACK;
  END;
END;
/

PROMPT === Phase VII restriction test finished ===
