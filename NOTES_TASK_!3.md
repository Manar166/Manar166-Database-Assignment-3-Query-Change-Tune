### Task 13 — The Nightly Website Sync

**Objective:** Keep the public website course catalog synchronized with the academic courses table.

**Implementation:**

- Created `dbo.WebCourseCatalog` as the target table
- Used `MERGE` with `academic.Courses` as the source
- Matched courses using their IDs
- Inserted new active courses
- Updated changed course codes, titles, credit hours, and visibility
- Hid inactive or missing courses without deleting their records
- Used `OUTPUT $action` to display the operations performed

**Testing Plan:**

1. Run the MERGE to populate and synchronize the website catalog
2. Rename one active course and deactivate another
3. Run the MERGE again to apply both changes
4. Run it a third time without modifying the source

**Expected Result:** The third run returns zero changed rows confirming idempotent synchronization

**Conclusion:** MERGE allows conditional inserts and updates within a single SQL statement while OUTPUT reports the affected rows