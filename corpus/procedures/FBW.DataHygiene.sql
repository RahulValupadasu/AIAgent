USE [99998F - FBW Training - RV]
GO

/****** Object:  StoredProcedure [FBW].[DataHygiene]    Script Date: 12/4/2026 2:44:16 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:      Daniel Mullin (originally Anton Hofman)
-- Create date: May 1, 2025
-- Description: VBA/SQL code porting from UNHCR Segmentation
-- =============================================
ALTER PROCEDURE [FBW].[DataHygiene]
AS
BEGIN
    SET NOCOUNT ON
    PRINT '----Running Data Hygiene----'

    DELETE FROM Export
    WHERE Primary_Addressee Like '%Estate of%'
       OR Primary_Org_Name Like '%Estate of%'
    PRINT '    Removed Estate Records: ' + cast(@@ROWCOUNT as varchar(max))

    DELETE FROM Export
    WHERE isnull([Preferred_Country], 'Canada') NOT IN ('Canada')
    PRINT '    Removed NON Canadian: ' + cast(@@ROWCOUNT as varchar(max))

    --UPDATE Export SET Preferred_Phone1 = Null WHERE Preferred_Phone1 LIKE '%@%'
    --PRINT '    Blanked Email in Phone Field Records: ' + cast(@@ROWCOUNT as varchar(max))

    --DELETE FROM EXPORT WHERE PRIMARY_ID IN (
    --    select PRIMARY_ID from export where
    --    (nullif(Preferred_Addrline1,'') is null AND
    --    nullif(Preferred_Addrline2,'') is null AND
    --    nullif(Preferred_Addrline3,'') is null)
    --    OR
    --    (
    --    nullif(Preferred_City,'') is null AND
    --    nullif(Preferred_Postal_Code,'') is null
    --    )
    --    EXCEPT
    --    SELECT PRIMARY_ID FROM EXPORT WHERE Preferred_Addrline1 IS NOT NULL AND PREFERRED_PROVINCESTATE IS NOT NULL
    --)
    --PRINT '    Removed Missing Address Records: ' + cast(@@ROWCOUNT as varchar(max))
END
GO
