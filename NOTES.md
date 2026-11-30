```text

the query gets the top 15 record that have not fully paid and overdue ordered by the highest reamaining balance 
It joins finance.Invoices with identity.StudentProfiles to retrieve the student's number

it also calculates the TotalAmount - PaidAmount
and decides the urgency 

Expected Execution Plan (Before Execution):

1- Clustered Index scan : sql server scans the table  Invoices to find overdue invoices with outstanding balance
2-Filter To apply the conditions PaidAmount < TotalAmount and DueAtUtc < SYSUTCDATETIME()
3-Compute Scalar: To calculate the Remaining balance and Urgency classification
4- inner join: the sql server decides the algorithm of join (hash match or nested loop) To join Invoices with StudentProfiles using the StudentId 
5-Sort (Top N Sort): To identify the 15 invoices with the highest remaining balances
6-Top: To return only 15 rows. This operation may be combined with the sort

The actual execution plan may differ depending on the indexes, table size, statistics and SQL Server optimizer decisions

3. Actual Execution Results

Table 'StudentProfiles'. Scan count 0, logical reads 327, physical reads 5
Table 'Invoices'. Scan count 9, logical reads 11007, physical reads 0

SQL Server Execution Times:
  CPU time = 503 ms,  elapsed time = 257 ms.

SQL Server Execution Times:
  CPU time = 0 ms,  elapsed time = 0 ms.



### Clustered Index Scan - on `finance.Invoices`

The actual execution plan contains a Clustered Index Scan on `finance.Invoices`

**Estimated Properties:**
- Estimated Rows: 204,854
- Estimated Rows to be Read: 700,000
- Estimated CPU Cost: 0.0962696
- Estimated I/O Cost: 7.71794
- Estimated Operator Cost: 7.81421 (78%)
- Estimated Row Size: 62 bytes
- Estimated Subtree Cost: 7.81421

**Execution Properties:**
- Physical Operation: Clustered Index Scan
- Logical Operation: Clustered Index Scan
- Number of Executions: 8
- Parallel: True
- Ordered: False
- Forced Index: False
- ForceScan: False
- Storage: RowStore
- Actual Rebinds: 0
- Actual Rewinds: 0

**Analysis:**

SQL Server selected a Clustered Index Scan to read invoice records and evaluate the filtering conditions

The operator has the highest estimated cost in the execution plan (78%). This percentage represents optimizer-estimated cost, not actual execution time

The operator was executed in parallel and was not forced by an explicit index or scan hint

The estimated output was 204,854 rows, while the estimated number of rows to be read was 700,000. This indicates that SQL Server expected a substantial number of rows to be filtered out

The actual row counts and predicate should be examined to evaluate the accuracy of these estimates and the filtering behavior






### Clustered Index Scan Predicate Analysis

The Predicate property shows that SQL Server applies the following conditions directly inside the Clustered Index Scan:

```sql
i.DueAtUtc < SYSUTCDATETIME()
AND i.PaidAmount < i.TotalAmount
```

The operator reads 700,000 invoice rows and returns 399,521 rows that satisfy the conditions

The optimizer estimated 204,854 output rows, which is significantly lower than the actual result

**Difference between expected and actual plan:**

I initially expected a separate Filter operator to apply the WHERE conditions

However, the actual execution plan does not contain a separate Filter operator. Instead, SQL Server evaluates the conditions within the Clustered Index Scan using its Predicate property

This avoids the need for a separate filtering operator, although the Scan still reads a large number of invoice rows
-------------------------------
### Compute Scalar 

The Compute Scalar operator calculates the remaining invoice balance

**Defined Values:**

`Remaining = TotalAmount - PaidAmount`

The Defined Values property confirms that this operator computes the difference between the invoice's total amount and its paid amount

This calculated value is required by the `ORDER BY Remaining DESC` clause to identify invoices with the highest outstanding balances

**Operator Properties:**

- Physical Operation: Compute Scalar
- Logical Operation: Compute Scalar
- Estimated Execution Mode: Row
- Estimated Operator Cost: 0.00875 (approximately 0%)
- Estimated CPU Cost: 0.00875
- Estimated I/O Cost: 0
- Estimated Subtree Cost: 7.82296
- Estimated Number of Executions: 1
- Estimated Rows Per Execution: 204,854
- Estimated Rows for All Executions: 204,854
- Estimated Row Size: 71 bytes
- Node ID: 6
 
**Analysis:**

The operator has a relatively small estimated cost because it performs an arithmetic calculation rather than reading additional data pages

Its estimated subtree cost includes the cost of the preceding Clustered Index Scan

The actual number of processed rows should be verified from the operator's runtime properties

The urgency classification is calculated separately by another Compute Scalar operator in the execution plan

------------------------------
### Clustered Index Seek  StudentProfiles 

The actual execution plan uses a Clustered Index Seek on `[identity].StudentProfiles` through the `PK_StudentProfiles` index

**Operator Properties:**

- Physical Operation: Clustered Index Seek
- Logical Operation: Clustered Index Seek
- Actual Rows Returned: 109
- Actual Rows Read: 109
- Actual Number of Executions: 109
- Estimated Number of Executions: 15.9999732
- Estimated Rows Per Execution: 1
- Estimated Operator Cost: 0.0524706 (1%)
- Estimated CPU Cost: 0.0001581
- Estimated I/O Cost: 0.003125
- Estimated Row Size: 26 bytes
- Ordered: True
- Parallel: True
- Actual Rebinds: 0
- Actual Rewinds: 0
- Forced Index: False
- ForceScan: False
- ForceSeek: False
- Node ID: 8

**Analysis:**

SQL Server uses the clustered index on `StudentProfiles` to locate the student associated with each invoice

The seek is used with the Nested Loops join. SQL Server executes the seek repeatedly using the StudentId from the invoice as the lookup value

The operator executed 109 times and returned 109 rows in total, averaging one matching student profile per execution

The optimizer estimated approximately 16 executions, but the actual count was 109. This indicates an underestimation of the required lookups

The estimated operator cost is approximately 1% of the query plan

The seek allows SQL Server to retrieve matching student profiles without scanning the entire table for each invoice

key properties:

Actual Rows Returned: 109

Actual Rows Read: 109

Actual Executions: 109

Estimated Executions: approximately 16

Estimated Operator Cost: approximately 1%

Table Cardinality: 419,597

Ordered: True

Scan Direction: FORWARD

Storage: RowStore

Output List: StudentNumber

Seek Predicate:

StudentProfiles.Id = Invoices.StudentId

SQL Server uses the StudentId value from each invoice to seek the matching student profile through its clustered primary-key index

The operator executed 109 times and returned 109 rows in total, averaging one matching student per execution

The estimated number of executions was approximately 16, but 109 executions were required. This indicates that the optimizer underestimated the number of student lookups.

The seek is efficient because SQL Server can use the index key to locate matching records rather than scanning the entire StudentProfiles table repeatedly


### Nested Loops (Inner Join) — Node 3

The actual execution plan uses a parallel Nested Loops Inner Join to combine invoice records with their matching student profiles.

**Operator Properties:**

- Physical Operation: Nested Loops
- Logical Operation: Inner Join
- Actual Execution Mode: Row
- Actual Number of Batches: 0
- Actual Rows Returned: 108
- Estimated Rows Returned: 15
- Number of Executions: 8
- Estimated Number of Executions: 1
- Estimated CPU Cost: 0.107205
- Estimated I/O Cost: 0
- Estimated Operator Cost: 0.0000094 (approximately 0%)
- Estimated Subtree Cost: 10.0312
- Estimated Row Size: 62 bytes
- Actual Rebinds: 0
- Actual Rewinds: 0
- Parallel: True
- Optimized: False
- WithOrderedPrefetch: True
- Node ID: 3

**Outer References:**

`Invoices.StudentId; Expr1006`

**Analysis:**

SQL Server selected Nested Loops to join invoices with student profiles
 For each qualifying outer-row lookup it uses the invoice's StudentId to locate the matching student through the clustered primary-key index on StudentProfiles.

The optimizer estimated a small join output of 15 rows
 making repeated index lookups a reasonable plan choice

The actual join produced 108 rows across parallel executions which is higher than the estimated 15 rows

The inner Clustered Index Seek executed 109 times compared with approximately 16 estimated executions

The operator also used Ordered Prefetch which helps SQL Server prepare inner-side data access during the join

The join's estimated local cost was very small while its subtree cost includes the cost of the supporting scan, sort, and seek operations.

-----------------------------
### Parallelism (Gather Streams) — Node 2

The actual execution plan contains a Parallelism operator with the logical operation Gather Streams.

**Operator Properties:**

- Physical Operation: Parallelism
- Logical Operation: Gather Streams
- Actual Execution Mode: Row
- Actual Number of Batches: 0
- Actual Rows Returned: 15
- Estimated Rows Returned: 15
- Number of Executions: 1
- Estimated Number of Executions: 1
- Estimated CPU Cost: 0.0286013
- Estimated I/O Cost: 0
- Estimated Operator Cost: 0.0286 (approximately 0%)
- Estimated Subtree Cost: 10.0598
- Estimated Row Size: 62 bytes
- Actual Rebinds: 0
- Actual Rewinds: 0
- Parallel: True
- Order By: Expr1002 Descending
- Node ID: 2

**Analysis:**

The Gather Streams operator merges the results from parallel workers into one output stream

The Order By property shows `Expr1002 Descending`, where Expr1002 represents the calculated remaining balance (`TotalAmount - PaidAmount`)

This allows SQL Server to produce rows in the required descending order for the final Top operator

The operator returned 15 rows, matching the optimizer's estimated 15 rows

The operator's estimated local cost was 0.0286, while the estimated subtree cost was 10.0598 because it includes the cost of the preceding operators

The presence of Gather Streams confirms that the execution plan used parallel processing


-----------------------------------
### Top Operator — Node 1

The Top operator limits the final result to 15 rows, as specified by `SELECT TOP (15)`.

**Operator Properties:**

- Physical Operation: Top
- Logical Operation: Top
- Actual Execution Mode: Row
- Actual Number of Batches: 0
- Actual Rows Returned: 15
- Estimated Rows Returned: 15
- Actual Number of Executions: 1
- Estimated Number of Executions: 1
- Estimated CPU Cost: 0.0000015
- Estimated I/O Cost: 0
- Estimated Operator Cost: approximately 0% (rounded)
- Estimated Subtree Cost: 10.0598
- Estimated Row Size: 62 bytes
- Actual Rebinds: 0
- Actual Rewinds: 0
- Estimated Rebinds: 0
- Estimated Rewinds: 0
- Is Percent: False
- Is Row Count: False
- Parallel: False
- Top Expression: 15
- With Ties: False
- Node ID: 1

**Analysis:**

SQL Server uses the Top operator because the query explicitly requests the first 15 rows

The preceding operators provide the rows ordered by remaining balance in descending order

The actual and estimated output row counts both equal 15, so the final row-count estimate is accurate

The operator executes once in a serial section of the plan, after the Gather Streams operator has combined the parallel execution streams

With Ties is False, so additional invoices with the same remaining balance as the fifteenth invoice are not automatically included

The operator's local estimated cost is negligible compared with the scan and sort operations


-----------------------------------------------------------

### Compute Scalar — Node 0

The final Compute Scalar operator calculates the invoice urgency classification.

**Defined Values:**

`Expr1003 = CASE WHEN DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END`

**Operator Properties:**

- Physical Operation: Compute Scalar
- Logical Operation: Compute Scalar
- Estimated CPU Cost: 0.0000015
- Estimated I/O Cost: 0
- Estimated Operator Cost: approximately 0% (rounded)
- Estimated Number of Executions: 1
- Estimated Rows: 15
- Estimated Row Size: 61 bytes
- Estimated Subtree Cost: 10.0598
- Parallel: False
- Node ID: 0

**Analysis:**

This operator calculates the urgency classification using the invoice due date

An invoice is classified as Urgent if its due date is more than 60 days before the current UTC time; otherwise, it is classified as Normal

The operator appears after the Top operator because the urgency calculation is not required for sorting or selecting the highest remaining balances

The operator has a negligible estimated local cost and does not directly perform storage I/O

The output contains the invoice number, student number, remaining balance, and urgency classification


------------------------------------------
## Expected vs. Actual Execution Plan

Most of my predictions were consistent with the actual execution plan.

**Correct predictions:**

- A Clustered Index Scan was used on `finance.Invoices`.
- Compute Scalar was used to calculate the remaining balance.
- A Sort operator was used to order invoices by the highest remaining amount.
- A Nested Loops Inner Join was used to match invoices with student profiles.
- A Top operator returned the first 15 rows.

**Differences from my expectations:**

1. **Filter:** I expected a possible separate Filter operator, but SQL Server applied the filtering conditions directly inside the Clustered Index Scan through its Predicate property.

2. **Parallelism:** I did not initially predict the Gather Streams operator. The actual plan used parallel execution and merged the worker streams into one ordered output.

3. **Sort Spill:** I did not expect the Sort operator to spill to `tempdb`. The actual plan showed a spill level of 1 across 8 worker threads, with 2,635 pages written and 2,635 pages read.

4. **Cardinality estimation:** The optimizer estimated 204,854 output rows from the invoice scan, while the actual scan returned 399,521 rows.

5. **Index Seek:** The optimizer selected a Clustered Index Seek on `StudentProfiles`. The seek executed 109 times, compared with approximately 16 estimated executions.

**Conclusion:**

The plan shows that the main estimated costs came from scanning invoice data and sorting the remaining balances.

The Sort Spill introduced additional `tempdb` I/O, and the mismatch between estimated and actual row counts may have contributed to inefficient resource allocation.

The query returned 15 rows, with 11,337 base-table logical reads, 515 ms of CPU time, and 239 ms of elapsed time.

```
