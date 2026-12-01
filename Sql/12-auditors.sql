
USE LmsTrainingLab;
GO

DECLARE @ActorUserId BIGINT = 1; -- Verify actual user ID
DECLARE @ChangedAt DATETIME2(7) = SYSUTCDATETIME();

DECLARE @Changes TABLE
(
    CourseId INT,
    OldScore DECIMAL(5,2),
    NewScore DECIMAL(5,2)
);

BEGIN TRY
    BEGIN TRANSACTION;

    -- Update courses and capture changes
    UPDATE c
    SET PassingScore = 65
    OUTPUT
        INSERTED.Id,
        DELETED.PassingScore,
        INSERTED.PassingScore
    INTO @Changes
    (
        CourseId,
        OldScore,
        NewScore
    )
    FROM academic.Courses AS c
    INNER JOIN academic.Departments AS d
        ON c.DepartmentId = d.Id
    WHERE d.Code = 'DSAI'
      AND (c.PassingScore <> 65 OR c.PassingScore IS NULL);

 
    INSERT INTO operations.AuditLogs
    (
        OccurredAtUtc,
        ActorUserId,
        ActionCode,
        EntitySchema,
        EntityName,
        EntityKey,
        OldValuesJson,
        NewValuesJson
    )
    SELECT
        @ChangedAt,
        @ActorUserId,
        'UPDATED',
        'academic',
        'Courses',
        CONVERT(NVARCHAR(200), CourseId),
        CONCAT('{"PassingScore":', COALESCE(CONVERT(VARCHAR(30), OldScore), 'null'), '}'),
        CONCAT('{"PassingScore":', COALESCE(CONVERT(VARCHAR(30), NewScore), 'null'), '}')
    FROM @Changes;

    

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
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

    -- Preserve original announcement IDs without IDENTITY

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

