### Task 7.1 — Optimize March 2026 User Search

**Problem:**

The original query uses `YEAR()` and `MONTH()` on the indexed `CreatedAtUtc` column, making the predicate non-SARGable.

**Before:**
```sql
SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
  AND MONTH(CreatedAtUtc) = 3;
```

**After:**
```sql
SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '20260301'
  AND CreatedAtUtc < '20260401';
```

**Actual Performance Comparison:**

| Metric         | Before     |     After      |
|----------------|------------|----------------|
| Operator       | Index Scan | Index Seek     |
| Rows Returned  | 6,928      |    6,928       |
| Logical Reads  | 4,623      |      77        |
| Physical Reads | 3          |      2         |
| CPU Time       | 47 ms      | 0 ms (rounded) |
| Elapsed Time   | 126 ms     | 59 ms          |

**Analysis:**

The optimized query uses a SARGable date-range predicate, allowing SQL Server to perform an Index Seek on `IX_Users_CreatedAtUtc`

Logical reads decreased from 4,623 to 77, a reduction of approximately **98.33%**

Both queries returned 6,928 rows. The date conditions are logically equivalent for this task

The observed elapsed time also decreased from 126 ms to 59 ms, although execution time may vary between runs

**Conclusion:**

Removing functions from the indexed column significantly reduced the number of logical reads while preserving the query results

                                       -----------------------------------------
### Task 7.2 — Optimize Payments from the Last 30 Days

**Problem:**

The original query applies `DATEDIFF()` to the indexed `PaidAtUtc` column, making the predicate non-SARGable.

**Before:**
```sql
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc, SYSUTCDATETIME()) <= 30;
```

**After:**
```sql
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(
    DAY, -30, CONVERT(DATE, SYSUTCDATETIME())
);
```

**Measured Performance:**

| Metric           | Before  | After          |
|----------------- |---------|----------------|
|  Rows Returned   | 20,018  | 20,018         |
|  Logical Reads   | 1,871   | 96             |
|  Physical Reads  | 3       | 0              |
| Read-Ahead Reads | 1,867   | 0              |
|    CPU Time      | 63 ms   | 0 ms (rounded) |
|   Elapsed Time   | 154 ms  | 221 ms         |

**Analysis:**

The optimized query moves the date calculation to the constant side of the comparison, leaving `PaidAtUtc` available for an index range seek

Logical reads decreased from 1,871 to 96, a reduction of approximately **94.87%**

Both queries returned 20,018 rows. The rewritten condition preserves the original `DATEDIFF(DAY, ...) <= 30` calendar-day boundary semantics

Although logical reads decreased substantially, elapsed time increased in this measurement from 154 ms to 221 ms. This shows that lower logical reads do not necessarily guarantee lower elapsed time in a single execution

   ---------------------------------------------
### Task 7.3 — Last Names Starting with "Abd"

**Problem:**

The original query applies `LEFT()` to the indexed `LastName` column, making the predicate non-SARGable.

**Before:**
```sql
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';
```

**After:**
```sql
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';
```

**Actual Performance Comparison:**

| Metric              | Before            |     After         |
|-------------------- |-------------------|-------------------|
| Execution Plan      | Index Scan        | Index Seek        |
| Index Used          | IX_Users_LastName | IX_Users_LastName |
| Rows Returned       | 14,780            | 14,780            |
| Logical Reads       | 5,684             | 204               |
| CPU Time            | 62 ms             | 16 ms             |
| Elapsed Time        | 4,408 ms          | 241 ms            |
|Estimated Query Cost | 97%               | 3%                |

**Analysis:**

The original query uses `LEFT(LastName, 3)`, which prevents efficient range seeking on the indexed column

The optimized query uses `LIKE N'Abd%'`, allowing SQL Server to perform an Index Seek on `IX_Users_LastName`

Logical reads decreased by approximately **96.41%**, from 5,684 to 204

Both queries returned 14,780 rows, preserving the original search results

The optimizer estimated that the original query accounted for 97% of the combined batch cost, compared with only 3% for the optimized query

**Conclusion:**

Replacing the function on the indexed column with a SARGable prefix search significantly improved data-access efficiency


----------------------------------------------

### Task 7.4 — Remove Arithmetic from an Indexed Column

**Problem:**

The original query performs arithmetic on the `Id` column in the WHERE clause. This makes the condition non-SARGable and prevents efficient direct index lookup

**Before:**
```sql
SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;
```

**After:**
```sql
SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;
```

**Measured Performance:**

| Metric         | Before   | After           |
|----------------|----------|-----------------|
| Rows Returned  | 1        | 1               |
| Logical Reads  | 130,937  | 4               |
| Physical Reads | 0        | 0               |
| Scan Count     | 9        | 0               |
| CPU Time       | 1,453 ms | 0 ms (rounded)  |
| Elapsed Time   | 478 ms   | 125 ms          |

**Analysis:**

The original query applies arithmetic to the `Id` column, making efficient index seeking difficult

The optimized query compares `Id` directly with the constant `50000`

Logical reads decreased from 130,937 to 4, a reduction of approximately **99.997%**

Both queries returned one row. The rewritten condition is mathematically equivalent for valid integer values in this case

The observed execution time also decreased, although runtime can vary between executions



**Conclusion:**

Removing arithmetic from the indexed column dramatically reduced logical reads and improved data-access efficiency

 ----------------------------------------------
 ### Task 7.5 — Implicit Conversion

**Problem:**

The original query compares the `VARCHAR` column `InvoiceNumber` with an `NVARCHAR` literal using the `N` prefix.

This data type mismatch can cause an implicit conversion and negatively affect index usage.

**Before:**
```sql
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';
```

**After:**
```sql
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';
```

**Actual Performance Comparison:**

| Metric                        | Before | After          |
|-------------------------------|--------|----------------|
| Rows Returned                 | 0      | 0              |
| Logical Reads                 | 3,422  | 3              |
| CPU Time                      | 143 ms | 0 ms (rounded) |
| Elapsed Time                  | 93 ms  | 109 ms         |
| Relative Estimated Query Cost | ~100%  | ~0%            | 

**Actual Execution Plan:**

- Before: Nonclustered Index Scan on `IX_Invoices_Number`, Repartition Streams, Nested Loops, Key Lookup, and Gather Streams
- After: Nonclustered Index Seek on `IX_Invoices_Number`, Nested Loops, and Key Lookup

**Analysis:**

The original query uses an `NVARCHAR` literal, while the indexed column is `VARCHAR`

In the observed execution plan, the original query used an Index Scan instead of an efficient seek

After removing the `N` prefix, SQL Server used an Index Seek

Logical reads decreased from 3,422 to 3, a reduction of approximately 99.91%

Both queries returned zero rows, and the improved access method avoided scanning a large portion of the index

The Before plan displayed a warning at the SELECT operator. Its exact details should be confirmed from the Warnings property

**Conclusion:**

Matching the literal's data type to the indexed column allowed SQL Server to use a more efficient access path and substantially reduced logical reads
---------------------------------------------

### Task 7.6 — Login Screen Optimization

**Problem:**

The original query uses `UPPER()` on the indexed Email column, preventing efficient direct index seeking. The Email column uses a case-insensitive collation, so `UPPER()` is unnecessary.

**Before:**

```sql
DECLARE @Email NVARCHAR(320) = N'...';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);
```

**After:**

```sql
DECLARE @Email NVARCHAR(320) = N'...';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;
```

**Actual Performance Comparison:**

| Metric                        | Before                | After          |
|------------------------------ |-----------------------|----------------|
| Execution Plan                | Index Scan            | Index Seek     |
| Index Used                    | IX_Users_CreatedAtUtc | IX_Users_Email |
| Rows Returned                 | 0                     | 0              |
| Logical Reads                 | 4,623                 | 3              |
| CPU Time                      | 78 ms                 | 0 ms (rounded) |
| Elapsed Time                  | 82 ms                 | 1 ms           |
| Relative Estimated Query Cost | ~100%                 | ~0%            |

**Analysis:**

The original query applies `UPPER()` to the indexed Email column, resulting in an Index Scan followed by Nested Loops and Key Lookup

The optimized query removes the unnecessary function, allowing SQL Server to use an Index Seek on `IX_Users_Email`

Logical reads decreased from 4,623 to 3, a reduction of approximately **99.94%**

The optimized plan does not require a Key Lookup because the Email index covers the requested columns

Both queries returned zero rows in this test. Under a case-insensitive column collation, the rewritten comparison preserves the intended matching behavior

**Conclusion:**

Removing the unnecessary `UPPER()` function allowed more efficient index access and dramatically reduced logical reads

-----------------------------------------------------------
### Task 7.7 — Optional Search Parameter

**Problem:**

The original query uses an optional parameter condition that must work with both NULL and non-NULL values

 This can result in a reusable execution plan that is not optimal for the current search value

**Before:**
```sql
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName);
```

**After:**
```sql
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName)
OPTION (RECOMPILE);
```

**Performance Results:**

| Metric               | Before            | After             |
|----------------------|-------------------| ------------------|
| Execution Plan       | Index Scan        | Index Seek        |
| Index                | IX_Users_LastName | IX_Users_LastName |
| Rows Returned        | 14,782            | 14,782            |
| Estimated Rows       | 140,509           | 14,782            |
| Logical Reads        | 5,664             |  189              |
| CPU Time             | 31 ms             | 15 ms             |
| Elapsed Time         | 186 ms            | 206 ms            |
| Estimated Query Cost | 97%               | 3%                |

**Explanation:**

The original query used an Index Scan because the optional condition must support both NULL and non-NULL values

Adding `OPTION (RECOMPILE)` allowed SQL Server to optimize the query for the current value of `@LastName = N'Hassan'`

The optimizer selected an Index Seek instead of an Index Scan, and the estimated row count became accurate

Logical reads decreased from 5,664 to 189, an improvement of approximately **96.66%**

Although logical reads decreased significantly, elapsed time increased slightly in this execution

**Conclusion:**

`OPTION (RECOMPILE)` generated a more efficient execution plan for the current parameter value, reducing the logical reads while returning the same rows

-------------------------------------------------------------------

### Task 7.8 — SUBSTRING vs LIKE

**Problem:**

Using `SUBSTRING()` on the indexed `Email` column makes the WHERE condition non-SARGable, preventing efficient index range seeking

**Before:**

```sql
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE SUBSTRING(Email, 1, 5) = 'ahmed';
```

**After:**

```sql
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email LIKE 'ahmed%';
```

**Actual Performance Comparison:**

| Metric                        | Before            | After          |
|-------------------------------|-------------------|----------------|
| Execution Plan                | Index Scan        | Index Seek     |
| Index Used                    | IX_Users_LastName | IX_Users_Email |
| Rows Returned                 | 7,810             | 7,810          |
| Logical Reads                 | 5,684             | 106            |
| CPU Time                      | 31 ms             | 0 ms (rounded) |
| Elapsed Time                  | 116 ms            | 205 ms         |
| Relative Estimated Query Cost | 98%               | 2%             |

**Analysis:**

The original query applies `SUBSTRING()` to the indexed Email column, making efficient index seeking difficult

The optimized query uses a SARGable prefix search with `LIKE 'ahmed%'`

The Actual Execution Plan confirms that SQL Server changed from an Index Scan on `IX_Users_LastName` to an Index Seek on `IX_Users_Email`

Logical reads decreased from 5,684 to 106, a reduction of approximately **98.14%**

Both queries returned 7,810 rows. The rewritten condition preserves the intended prefix search

Although elapsed time increased in this test, the optimized query performed significantly fewer logical reads

**Conclusion:**

Replacing `SUBSTRING()` with `LIKE 'ahmed%'` allowed efficient index seeking and substantially reduced the amount of data-access work