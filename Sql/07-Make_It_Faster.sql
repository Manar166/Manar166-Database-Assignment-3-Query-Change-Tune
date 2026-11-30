CREATE INDEX IX_Users_Email        ON [identity].Users (Email)        INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName     ON [identity].Users (LastName)     INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc) INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number    ON finance.Invoices (InvoiceNumber);

------------7.1----------------------------
SET STATISTICS IO ON
SET STATISTICS TIME ON

SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
AND MONTH(CreatedAtUtc) = 3;
SET STATISTICS TIME OFF
------After------
SET STATISTICS IO ON
SET STATISTICS TIME ON

SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >='20260301'
AND CreatedAtUtc<'20260401';

SET STATISTICS TIME OFF


------------7.2----------------------------

-- BEFORE----

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc, SYSUTCDATETIME()) <= 30;


-- AFTER-----


SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD( DAY, -30, CAST(SYSUTCDATETIME() AS DATE));

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;



------------7.3----------------------------


SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';

---After------
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%'

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
------------7.4----------------------------

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

---After----
SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
------------7.5----------------------------

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber
      = N'LAB-INV-2026-000001';


--- AFTER------

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
------------7.6----------------------------
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @Email NVARCHAR(320) = N'ahmed@gmail.com';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);

----After--------
SELECT
    Id,
    FirstName,
    LastName
FROM [identity].Users
WHERE Email = @Email;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
------------7.7----------------------------


SET STATISTICS IO ON;
SET STATISTICS TIME ON;

DECLARE @LastName NVARCHAR(100) = N'Hassan';

PRINT '======== BEFORE ========';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL
       OR LastName = @LastName);

PRINT '======== AFTER ========';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL
       OR LastName = @LastName)
OPTION (RECOMPILE);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

------------7.8----------------------------


SET STATISTICS IO ON;
SET STATISTICS TIME ON;

PRINT '===== BEFORE =====';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE SUBSTRING(Email, 1, 5) = 'ahmed';

PRINT '===== AFTER =====';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email LIKE 'ahmed%';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;




