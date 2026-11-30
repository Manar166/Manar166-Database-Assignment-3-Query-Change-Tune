## Task 10 — The CTO's Question

**Question:** When should we use numbers and when should we use GUIDs for IDs? Explain the trade-offs

### Numeric IDs (INT / BIGINT)

Numeric IDs are generally preferred for centralized databases where identifiers can be generated using `IDENTITY` or a sequence

**Advantages:**
- Smaller storage size: INT uses 4 bytes and BIGINT uses 8 bytes
- Smaller indexes and lower memory usage
- Efficient joins, sorting, and comparisons
- Sequential values generally support efficient index insertions

**Disadvantages:**
- Generating unique IDs across independent databases requires coordination
- INT has a limited range and may eventually be exhausted in very large tables
- Sequential IDs are predictable and may expose record volume or ordering

### GUIDs (UNIQUEIDENTIFIER)

GUIDs are useful in distributed systems where different applications, servers, or databases must generate unique identifiers independently

**Advantages:**
- Can be generated without a central database server
- Extremely low probability of collisions when generated correctly
- Useful for distributed systems, synchronization, and data merging
- Identifiers can be generated before inserting records

**Disadvantages:**
- Require 16 bytes of storage
- Increase index size and potentially reduce cache efficiency
- Comparisons and joins may require more resources than smaller numeric keys
- Random GUIDs generated with `NEWID()` can cause page splits and index fragmentation, especially when used as clustered keys

### Recommendation

Use **INT** for small or medium centralized tables

Use **BIGINT** for large or high-growth tables where numeric IDs are appropriate

Use **GUIDs** when independent ID generation, distributed systems, offline creation, or cross-database merging are important requirements

Avoid using random GUIDs as clustered keys on high-insert tables unless there is a specific reason

A hybrid design is also possible: use a BIGINT as the internal primary key and a GUID as a separate unique public identifier

