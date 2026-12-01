
CREATE TABLE academic.PassMarkAudit
(
    AuditId BIGINT IDENTITY(1,1) PRIMARY KEY,
    CourseId BIGINT NOT NULL,
    OldPassingScore DECIMAL(5,2) NULL,
    NewPassingScore DECIMAL(5,2) NULL,
    ChangedAtUtc DATETIME2(7) NOT NULL,
    ChangedBy SYSNAME NOT NULL
);


DECLARE @DepartmentId BIGINT = 3;
DECLARE @ChangedAtUtc DATETIME2(7) = SYSUTCDATETIME();
DECLARE @ChangedBy SYSNAME = ORIGINAL_LOGIN();

UPDATE academic.Courses
SET PassingScore = 65
OUTPUT
    INSERTED.Id,
    DELETED.PassingScore,
    INSERTED.PassingScore,
    @ChangedAtUtc,
    @ChangedBy
INTO academic.PassMarkAudit
(
    CourseId,
    OldPassingScore,
    NewPassingScore,
    ChangedAtUtc,
    ChangedBy
)
WHERE DepartmentId = @DepartmentId
  AND (
      PassingScore <> 65
      OR PassingScore IS NULL
  );

------------------------12.2------------

   SELECT TOP (0)
        Id + 0 AS Id,
        SectionId,
        Title,
        Body,
        PublishedAtUtc,
        ExpiresAtUtc,
        CreatedByUserId,
        CreatedAtUtc,
        UpdatedAtUtc,
        Status
    INTO communication.AnnouncementsArchive
    FROM communication.Announcements;

  

-- 1. Make the archive ID NOT NULL
ALTER TABLE communication.AnnouncementsArchive
ALTER COLUMN Id INT NOT NULL;

-- 2. Add the primary key
ALTER TABLE communication.AnnouncementsArchive
ADD CONSTRAINT PK_AnnouncementsArchive
PRIMARY KEY (Id);


GO

-- STEP 2: Check that the archive ID is not IDENTITY
SELECT
    name,
    is_identity
FROM sys.columns
WHERE object_id =
    OBJECT_ID(N'communication.AnnouncementsArchive')
  AND name = 'Id';
GO



DECLARE @CutoffDate DATETIME2(7) =
    DATEADD(MONTH, -6, SYSUTCDATETIME());

DELETE FROM communication.Announcements
OUTPUT
    DELETED.Id,
    DELETED.SectionId,
    DELETED.Title,
    DELETED.Body,
    DELETED.PublishedAtUtc,
    DELETED.ExpiresAtUtc,
    DELETED.CreatedByUserId,
    DELETED.CreatedAtUtc,
    DELETED.UpdatedAtUtc,
    DELETED.Status
INTO communication.AnnouncementsArchive
(
    Id,
    SectionId,
    Title,
    Body,
    PublishedAtUtc,
    ExpiresAtUtc,
    CreatedByUserId,
    CreatedAtUtc,
    UpdatedAtUtc,
    Status
)
WHERE ExpiresAtUtc < @CutoffDate;

