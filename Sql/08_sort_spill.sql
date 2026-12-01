SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT TOP (15)
       i.InvoiceNumber,
       sp.StudentNumber,
       i.TotalAmount - i.PaidAmount AS Remaining,
CASE WHEN i.DueAtUtc < DATEADD(DAY, -60, SYSUTCDATETIME()) THEN 'Urgent' ELSE 'Normal' END 
AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY Remaining DESC;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;

---- try to fix

USE LmsTrainingLab;
GO

UPDATE STATISTICS finance.Invoices
WITH FULLSCAN;
GO
---------------------


USE LmsTrainingLab;
GO

ALTER TABLE finance.Invoices
ADD RemainingBalance AS
    (TotalAmount - PaidAmount) PERSISTED;
GO

CREATE NONCLUSTERED INDEX IX_Invoices_RemainingBalance
ON finance.Invoices (RemainingBalance DESC)
INCLUDE (
    InvoiceNumber,
    StudentId,
    DueAtUtc,
    TotalAmount,
    PaidAmount
);
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT TOP (15)
    i.InvoiceNumber,
    sp.StudentNumber,
    i.RemainingBalance AS Remaining,
    CASE
        WHEN i.DueAtUtc <
             DATEADD(DAY, -60, SYSUTCDATETIME())
        THEN 'Urgent'
        ELSE 'Normal'
    END AS Urgency
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = i.StudentId
WHERE i.PaidAmount < i.TotalAmount
  AND i.DueAtUtc < SYSUTCDATETIME()
ORDER BY i.RemainingBalance DESC
OPTION (RECOMPILE);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
