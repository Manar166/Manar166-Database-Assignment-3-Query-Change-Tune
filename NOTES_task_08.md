### Task 8 — Before and After Comparison

**Before the Fix:**

- Estimated Sort Rows: 15
- Actual Sort Rows: 105
- Spill Level: 1
- Spilled Threads: 8
- Pages Written to tempdb: 2,650
- Pages Read from tempdb: 2,650
- Granted Memory: 35,328 KB
- Used Memory: 35,328 KB
- Logical Reads: 11,337
- Elapsed Time: 418 ms

**After the Fix:**

- Sort Operator: Eliminated
- Sort Spill Warning: Absent
- Logical Reads: 174
- Elapsed Time: 39 ms

**Analysis:**

The original execution plan contained a Sort operator that spilled data to tempdb. The estimated Sort output was 15 rows, while the actual output was 105 rows across parallel executions.

The Sort used all 35,328 KB of its granted memory and spilled intermediate data to tempdb, writing and reading 2,650 pages.

Updating statistics alone did not eliminate the spill.

The final fix was to create a computed column for the remaining invoice balance and a nonclustered index ordered by that value.

The new execution plan used the ordered index without a separate Sort operator, eliminating the Sort Spill warning.

Logical reads decreased by **98.47%**, and measured elapsed time decreased by **90.67%**.

**Conclusion:**

The new index avoided the expensive Sort operation and eliminated its tempdb spill. This fix removed the need for the Sort rather than directly correcting the original cardinality estimation error.