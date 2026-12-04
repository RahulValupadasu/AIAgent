USE [99998F - FBW Training - RV]GO/****** Object:  StoredProcedure [FBW].[CreateExportTable]    Script Date: 12/4/2026 2:47:48 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGO-- =============================================-- Author:    Daniel Mullin (Original Anton Hofman)-- Create date: May 1, 2025-- Description:  Create Export Table-- =============================================ALTER   PROCEDURE [FBW].[CreateExportTable]ASBEGINSET NOCOUNT ON;PRINT '----Running Export Creation----'--INSERT INTO EXPORT TABLEBEGINTRUNCATE TABLE Export


    INSERT INTO Export (Priority,


    Primary_ID,


    Segment,


    ParagraphCode1,


    DonationMatrix,


    PackageVersion,


    DataPanel,


    AppealCode,


    PackageCode,


    Docket,


    Primary_Import_ID,


    Primary_Key_Indicator,


    Primary_Title_1,


    Primary_First_Name,


    Primary_Middle_Name,


    Primary_Last_Name,


    Primary_Suffix_1,


    Spouse_ID,


    Spouse_Title_1,


    Spouse_First_Name,


    Spouse_Middle_Name,


    Spouse_Last_Name,


    Spouse_Suffix_1,


    Primary_Addressee,


    Primary_Salutation,


    Primary_Org_Name,


    Contact_Primary_Salutation,


    Contact_Title_1,


    Contact_First_Name,


    Contact_Middle_Name,


    Contact_Last_Name,


    Contact_Position,


    Preferred_Addrline1,


    Preferred_Addrline2,


    Preferred_Addrline3,


    Preferred_Addrline4,


    Preferred_Addrline5,


    Preferred_City,


    Preferred_ProvinceState,


    Preferred_Postal_Code,


    Preferred_Country,


    Preferred_Phone1,


    Preferred_Phone2,


    Preferred_Phone3,


    FirstGiftDate,


    FirstGiftAmount,


    LastGiftDate,


    LastGiftAmount,


    Custom1,


    Custom5,


    Custom12


    )SELECT Segmented.Segment,


    Segmented.[CnBio_ID],


    tblSegments.Segment,


    tblSegments.VariableParagraph1,


    tblSegments.DonationMatrix,


    tblSegments.PackageVersion,


    tblSegments.DataPanel,


    tblSegments.AppealCode,


    tblSegments.PackageCode,


    tblSegments.Docket,


    Segmented.[CnBio_Import_ID],    Segmented.[CnBio_Key_Indicator],


    Segmented.[CnBio_Title_1],


    Segmented.[CnBio_First_Name],


    Segmented.[CnBio_Middle_Name],


    Segmented.[CnBio_Last_Name],


    Segmented.[CnBio_Suffix_1],    Segmented.[CnSpSpBio_ID],    Segmented.[CnSpSpBio_Title_1],    Segmented.[CnSpSpBio_First_Name],    Segmented.[CnSpSpBio_Middle_Name],    Segmented.[CnSpSpBio_Last_Name],    Segmented.[CnSpSpBio_Suffix_1],ISNULL(Segmented.[CnAdrSal_Addressee], Segmented.[CnAdrSal_Addressee]),ISNULL(Segmented.[CnAdrSal_Salutation], Segmented.[CnAdrSal_Salutation]),    Segmented.[CnBio_Org_Name],


    Segmented.[CnRelCt_1_01_Primary_Salutation],    Segmented.[CnRelCt_1_01_Title_1],    Segmented.[CnRelCt_1_01_First_Name],    Segmented.[CnRelCt_1_01_Middle_Name],    Segmented.[CnRelCt_1_01_Last_Name],    Segmented.[CnRelOrg_1_01_Position],nullif(Segmented.[CnAdrPrf_Addrline1],''),nullif(Segmented.[CnAdrPrf_Addrline2],''),nullif(Segmented.[CnAdrPrf_Addrline3],''),nullif(Segmented.[CnAdrPrf_Addrline4],''),nullif(Segmented.[CnAdrPrf_Addrline5],''),


    Segmented.[CnAdrPrf_City],


    Segmented.[CnAdrPrf_Province],


    Segmented.[CnAdrPrf_Postal_Code],


    Segmented.[CnAdrPrf_ContryLongDscription],


    Segmented.[CnPh_1_01_Phone_number], --Segmented.[Home Phone],     Segmented.[CnPh_1_02_Phone_number], --Segmented.[Email],     Segmented.[CnPh_1_03_Phone_number],    Segmented.[CnFGf_1_Date],


    Segmented.[CnFGf_1_Amount],


    Segmented.[CnLGf_1_Date],


    Segmented.[CnLGf_1_Amount],


    Segmented.[CnBio_Constit_Code], --custom1Year(Segmented.[CnLGf_1_Date]), --custom5    Segmented.[Source]      --custom12FROM


    Segmented     


    INNER JOIN dbo.tblSegments ON Segmented.Segment = tblSegments.PriorityPRINT ('  Export Table Records: '+cast(@@ROWCOUNT as varchar(max)))ENDEND
