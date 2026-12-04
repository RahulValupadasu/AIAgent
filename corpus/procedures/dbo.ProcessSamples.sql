USE [99998F - FBW Training - RV]
GO

/****** Object:  StoredProcedure [dbo].[ProcessSamples]    Script Date: 12/4/2026 2:36:33 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[ProcessSamples]
    -- Add the parameters for the stored procedure here
    @RunSamples int
AS
BEGIN
    IF @RunSamples = 1
    BEGIN
        EXEC [_Master_]..uspRaiseMessage 'Selecting New Sample Records'
        exec dbo.SelectSamples -- Same Logic as we apply for Phase4 Minimum 6 Records, with maximum variability capture
        DROP TABLE IF EXISTS SelectedSamples
        Create table SelectedSamples (primary_ID varchar(100))
        insert into SelectedSamples select primary_id from Export where SampleRecord = 1
        PRINT ('    Sample Selected Records: ' + cast(@@ROWCOUNT as varchar(max)))
    END
    ELSE
    BEGIN
        EXEC [_Master_]..uspRaiseMessage 'Restoring Existing Sample Records'
        --Restore if the above table exists
        UPDATE E SET
            E.SampleRecord = 1
        from Export E
        inner join SelectedSamples S
            on E.primary_ID = S.primary_ID
        PRINT ('    Sample Recalled Records: ' + cast(@@ROWCOUNT as varchar(max)))
    END
END
GO
