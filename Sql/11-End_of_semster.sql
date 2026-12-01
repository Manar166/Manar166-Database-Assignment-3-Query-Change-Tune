
-------------11.1------------------
UPDATE academic.Courses
SET [PassingScore] = 65
WHERE Code LIKE 'DSAI%';

-----------11.2---------------------


UPDATE  [delivery].[Enrollments]
SET [FinalGrade] =
    CASE
        WHEN FinalScore >= 90 THEN 'A'
        WHEN FinalScore >= 80 THEN 'B'
        WHEN FinalScore >= 70 THEN 'C'
        WHEN FinalScore >= 60 THEN 'D'
        ELSE 'F'
    END
FROM [delivery].[Enrollments]AS e INNER JOIN [ref].[EnrollmentStatuses] AS s
ON e.EnrollmentStatusId=s.Id
where s.Code='COMPLETED'

-----------11.3---------------------
/*
I checked the identity.Roles table for the Teaching Assistant role
No matching record was found in the current database
*/

UPDATE [identity].[Roles]
SET IsDeleted=1
WHERE Name = N'Teaching Assistant'
  AND IsSystem = 0
  AND IsDeleted = 0;

-----------11.4---------------------
CREATE TABLE finance.PaymentStaging
(
    PaymentId INT,
    InvoiceId INT,
    Amount DECIMAL(18,2),
    PaidAtUtc DATETIME2
);

INSERT INTO finance.PaymentStaging
    (PaymentId, InvoiceId, Amount, PaidAtUtc)
VALUES
    (1, 101, 500.00, '2026-11-28'),
    (2, 102, 750.00, '2026-11-29'),
    (3, 103, 1000.00, '2026-11-30');

TRUNCATE TABLE finance.PaymentStaging;


-----------11.5---------------------
DROP TABLE IF EXISTS finance.PaymentStaging;

