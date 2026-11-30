Part 1 — DISTINCT on a Non-Unique Column


SELECT DISTINCT PaidAmount
FROM finance.Invoices;


Actual execution plan
The observed operators, in data-flow order (right to left in SSMS), were:
1. Nonclustered Index Scan on IX_Invoices_RemainingBalance — approximately 89% of the estimated plan cost. The scan supplies PaidAmount values for all 700,000 invoice rows. Although PaidAmount is an included column in this index, it is not its ordering key; the index is ordered by RemainingBalance instead
2. Hash Match (Partial Aggregate) — approximately 10% of estimated plan cost. It builds hash-based groups of matching PaidAmount values locally on parallel workers. Its observed combined output was 986 rows, which can still contain the same PaidAmount across different workers
3. Parallelism (Repartition Streams) — approximately 1% of estimated plan cost. It redistributes intermediate groups between workers for further duplicate removal
4. Sort (Distinct Sort) — displayed as approximately 0% after cost rounding. It sorts intermediate values and eliminates duplicates, producing 330 distinct values
5. Parallelism (Gather Streams) — combines the result streams into a single output of 330 rows.
Actual result: 330 distinct PaidAmount values from 700,000 input rows


Explanation

DISTINCT requires SQL Server to output one row for each different PaidAmount. Since the scan does not deliver rows ordered by PaidAmount, adjacent rows may contain unrelated values. In this measured parallel plan, SQL Server uses a partial hash aggregation followed by a distinct sort rather than relying on an ordered stream aggregate

The 89% / 10% / 1% values are optimizer-estimated relative costs within this plan, not elapsed-time percentages. The 986 rows are the combined partial-aggregation output across parallel execution; the 330 rows are the final distinct values

-----------------------------
Distinct Sort → Gather Streams

Part 2 — The Cheaper Alternative: Stream Aggregate


A Stream Aggregate can perform DISTINCT without a hash table or a separate sort when its input is already ordered by the DISTINCT column. It scans adjacent values, detects where one group ends and the next begins, and emits one result for each group


An index ordered by RemainingBalance does not supply this ordering even if PaidAmount is present as an included column. SQL Server could also sort first and then use a Stream Aggregate, but that sort has a cost and may remove the advantage. Even with an appropriately ordered index, the optimizer chooses the plan based on estimated cost; Stream Aggregate is not guaranteed


Part 3 — DISTINCT on an Already-Unique Column

SELECT DISTINCT Id
FROM finance.Invoices;


Actual execution plan
- Operator: Nonclustered Index Scan
- Index: IX_Invoices_Number
- Actual rows: 700,000
- Estimated rows: 700,000
- No Hash Match, Sort (Distinct Sort), or Stream Aggregate appears


Explanation

Id is the primary key of finance.Invoices, so every Id is already unique. SQL Server can prove that DISTINCT Id cannot remove any rows and therefore eliminates duplicate-removal work during optimization

The optimizer can read the Id values using the nonclustered index because a SQL Server nonclustered index on a table with a clustered primary key also carries the clustered key as its row locator. The plan still reads 700,000 rows because the query requests every distinct ID

The 35% query cost visible in the screenshot was a relative estimated batch cost in that particular comparison, not an actual runtime measurement

 of any duplicate-removal operator
Comparison and Conclusion


SELECT DISTINCT PaidAmount	Observed: Index Scan + Partial Hash Match + Repartition Streams + Distinct Sort + Gather Streams	Duplicates exist, and input is not ordered by PaidAmount
Ordered PaidAmount input	Possible: Stream Aggregate	An index beginning with PaidAmount can supply adjacent duplicate values without a separate sort



SELECT DISTINCT Id	Observed: Nonclustered Index Scan only	Primary-key uniqueness makes duplicate elimination unnecessary


Conclusion: SQL Server's choice of duplicate-removal strategy depends on the data's uniqueness, whether the input is already ordered by the DISTINCT key, available indexes, parallelism, and optimizer cost estimates. The observed PaidAmount plan returned 330 distinct values from 700,000 invoices, while the already-unique Id query needed no aggregation or distinct sort

