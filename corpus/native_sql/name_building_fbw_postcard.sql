SET NOCOUNT ON
 
DECLARE @ClientID int = (SELECT TOP 1 [ClientID] FROM [dbo].[vwProjectDetails])
 
/* Business Rules: Foodbank of Waterloo Region */
 
IF @ClientID = 251 
BEGIN
 
  /* Build Salutation & Addressee */
 
  IF OBJECT_ID('tempdb.dbo.#tmpNamesCleaningStep1', 'U') IS NOT NULL 
    DROP TABLE #tmpNamesCleaningStep1
 
 
SELECT
    w.[SeqNumber],
 
    -- Source Data
 
    Preferred_Language,
    Primary_Key_Indicator,
    Primary_Title_1,
    Primary_First_Name,
    Primary_Middle_Name,
    Primary_Last_Name,
    Primary_Suffix_1,
    Primary_Org_Name,
    Spouse_Title_1,
    Spouse_First_Name,
    Spouse_Middle_Name,
    Spouse_Last_Name,
    Spouse_Suffix_1,
 
 
    -- Data from Name Splitting
 
    [Prefix],
    [FirstNames],
    [Initials],
    [LastName],
    [Suffix],
    [SecondPrefix],
    [SecondFirstNames],
    [SecondInitials],
    [SecondLastName],
    [Organization],
 
    CASE
      WHEN [Primary_Key_Indicator] = 'O' AND [Contact_Primary_Addressee] IS NULL THEN NULL
      WHEN [Primary_Key_Indicator] = 'O' AND [Contact_Primary_Addressee] IS NOT NULL THEN [Contact_Primary_Addressee]
      WHEN [Primary_Key_Indicator] = 'I' THEN [Primary_Addressee]
    ELSE [Primary_Addressee]
    END AS [Cleaned_Addressee],
 
    CASE 
      WHEN [Primary_Key_Indicator] = 'O' AND [Contact_Primary_Salutation] IS NULL THEN 'Neighbour'
      WHEN [Primary_Key_Indicator] = 'O' AND [Contact_Primary_Salutation] IS NOT NULL THEN [Contact_Primary_Salutation]
      WHEN [Primary_Key_Indicator] = 'I' THEN
        CASE
          WHEN (Primary_Last_Name = Spouse_Last_Name OR [LastName] = [SecondLastName]) AND (Primary_First_Name IS NOT NULL OR FirstNames IS NOT NULL) AND (Spouse_First_Name IS NOT NULL OR SecondFirstNames IS NOT NULL)
          AND( LEN(REPLACE(ISNULL(Primary_First_Name, FirstNames),'.','')) <2 OR LEN(REPLACE(ISNULL(Spouse_First_Name,SecondFirstNames) ,'.','')) <2)
          AND Primary_Salutation not in ('Neighbour','Neighbours') THEN 'Neighbours'
          WHEN (Primary_Last_Name = Spouse_Last_Name OR [LastName] = [SecondLastName]) AND (Primary_First_Name IS NOT NULL OR FirstNames IS NOT NULL) AND (Spouse_First_Name IS NOT NULL OR SecondFirstNames IS NOT NULL) THEN ISNULL(Primary_First_Name, FirstNames) + ' & ' + ISNULL(Spouse_First_Name,SecondFirstNames)
          WHEN (Spouse_First_Name IS NOT NULL OR Spouse_Last_Name IS NOT NULL) AND (Primary_Salutation IS NULL OR Primary_Salutation IN ('Friend','Friends')) THEN 'Neighbours'
          WHEN Spouse_First_Name IS NULL and Spouse_Last_Name IS NULL AND CHARINDEX(' ', REPLACE(Primary_Salutation,'.','')) = 2 THEN 'Neighbour'
          WHEN [Primary_Salutation] like '%Family%' THEN LTRIM(REPLACE([Primary_Addressee],'The', ''))
          WHEN [Primary_Salutation] = [Primary_Last_Name] THEN [Primary_First_Name]
          WHEN [Primary_Salutation] = 'Friend' THEN 'Neighbour'
          WHEN [Primary_Salutation] = 'Friends' THEN 'Neighbours'      
        END
    ELSE [Primary_Salutation]
    END AS [Cleaned_Salutation],
 
 
    CASE
      WHEN Len([SecondFirstNames]) > 0 THEN
        CASE
          WHEN Len(Replace([FirstNames] + ' & ' + [SecondFirstNames], '.', '')) < 2 OR
            [FirstNames] + ' & ' + [SecondFirstNames] Like '%.%.%' AND Len(Replace(Replace([FirstNames] + ' & ' + [SecondFirstNames], '.', ''), ' ', '')) = 2 THEN Null
          ELSE [FirstNames] + ' & ' + [SecondFirstNames]
        END
      ELSE
        CASE
          WHEN Len(Replace(IsNull(Primary_First_Name, [FirstNames]), '.', '')) < 2 OR
            IsNull(Primary_First_Name, [FirstNames]) Like '%.%.%' AND Len(Replace(Replace(IsNull(Primary_First_Name, [FirstNames]), '.', ''), ' ', '')) = 2 THEN Null
          ELSE IsNull(Primary_First_Name, [FirstNames])
        END
    END AS [Cleaned_First_Name],
 
    CASE
      WHEN Len([SecondLastName]) > 0 AND SecondLastName <> LastName THEN
        CASE
          WHEN Len(Replace([LastName] + ' & ' + [SecondLastName], '.', '')) < 2 OR
            [LastName] + ' & ' + [SecondLastName] Like '%.%.%' AND Len(Replace(Replace([LastName] + ' & ' + [SecondLastName], '.', ''), ' ', '')) = 2 THEN Null
          ELSE [LastName] + ' & ' + [SecondLastName]
        END
      ELSE
        CASE
          WHEN Len(Replace(IsNull(Primary_Last_Name, [LastName]), '.', '')) < 2 OR
            IsNull(Primary_Last_Name, [LastName]) Like '%.%.%' AND Len(Replace(Replace(IsNull(Primary_Last_Name, [LastName]), '.', ''), ' ', '')) = 2 THEN Null
          ELSE IsNull(Primary_Last_Name, [LastName])
        END
    END AS [Cleaned_Last_Name]
 
 
  INTO #tmpNamesCleaningStep1
  FROM [Phase1_Cleansing].Working w LEFT JOIN
    Phase1_Cleansing.NameSplit_Output o ON o.[SeqNumber] = w.[SeqNumber]

  /* Build Additional Variable Content Fields */
 
  IF OBJECT_ID('tempdb.dbo.#tmpNamesCleaningStep2', 'U') IS NOT NULL 
    DROP TABLE #tmpNamesCleaningStep2
 
  SELECT
    *,
    CASE 
      WHEN (Primary_Last_Name = Spouse_Last_Name OR [LastName] = [SecondLastName]) AND ((Primary_First_Name IS NOT NULL OR FirstNames IS NOT NULL) AND (Spouse_First_Name IS NOT NULL OR SecondFirstNames IS NOT NULL)) THEN ISNULL(Primary_First_Name,FirstNames) + ' and ' + ISNULL(Spouse_First_Name,SecondFirstNames)
      WHEN Cleaned_Salutation in ('Neighbour','Neighbours') THEN NULL
    ELSE Cleaned_Salutation 
    END AS [Cleaned_VariableContent1],
 
    CASE
      WHEN [Primary_Last_Name] Like '%&%' THEN [Primary_First_Name] + ' ' + [Primary_Last_Name]
      ELSE [Cleaned_First_Name] + ' ' + ISNULL(Primary_Last_Name, [LastName]) 
    END AS [Cleaned_First_Last_Name],
 
    Cast(Null as varchar(255)) AS [Cleaned_LabelNameLine1],
 
    Cast(Null as varchar(255)) AS [Cleaned_LabelNameLine2],
 
    Cast(Null as varchar(255)) AS [Cleaned_NotePadName]
 
  INTO #tmpNamesCleaningStep2
  FROM #tmpNamesCleaningStep1
 
  /* Update Working table with Cleaned Data */
 
  

  --SELECT W.SeqNumber, w.Primary_ID, 
  --  w.[Primary_Addressee] , c.[Cleaned_Addressee],
  --  w.[Primary_Salutation] , c.[Cleaned_Salutation],
  --  w.[VariableContent1] , c.[Cleaned_VariableContent1],
  --  [VariableContent6] , c.[Cleaned_First_Name],
  --  [VariableContent7], c.[Cleaned_Last_Name],
  --  [VariableContent8] , c.[Cleaned_LabelNameLine1],
  --  [VariableContent10] , c.[Cleaned_NotePadName],
  --  [CleansingStatus] = CASE WHEN w.[Primary_Addressee] = c.[Cleaned_Addressee] AND w.[Primary_Salutation] = c.[Cleaned_Salutation] THEN 'As provided' ELSE 'Corrected by Business Rules' END
  --FROM [Phase1_Cleansing].[Working] w INNER JOIN
  --  #tmpNamesCleaningStep2 c ON c.[SeqNumber] = w.[SeqNumber]
  --  where w.CleansingStatus IS NULL
 
  UPDATE w
  SET
    w.[Primary_Addressee] = c.[Cleaned_Addressee],
    w.[Primary_Salutation] = c.[Cleaned_Salutation],
    w.[VariableContent1] = c.[Cleaned_VariableContent1],
    [VariableContent6] = c.[Cleaned_First_Name],
    [VariableContent7] = c.[Cleaned_Last_Name],
    [VariableContent8] = c.[Cleaned_LabelNameLine1],
    [CleansingStatus] = CASE WHEN w.[Primary_Addressee] = c.[Cleaned_Addressee] AND w.[Primary_Salutation] = c.[Cleaned_Salutation] THEN 'As provided' ELSE 'Corrected by Business Rules' END
  FROM [Phase1_Cleansing].[Working] w INNER JOIN
    #tmpNamesCleaningStep2 c ON c.[SeqNumber] = w.[SeqNumber]
    where w.CleansingStatus IS NULL
 
 
END
 
--select * from Phase1_Cleansing.Working
--where Primary_ID = '33091'
