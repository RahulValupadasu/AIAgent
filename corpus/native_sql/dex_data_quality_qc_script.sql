/*
======================================
Name:  DEX Quality Check SQL Script
Date:  June 19, 2024
Authors: Anton Hofman, Jeff Tomlinson
======================================
*/
 
use [99998F - FBW Holiday Donor];
BEGIN 
  BEGIN
    DROP TABLE IF EXISTS #tmpNetRecords;
    SELECT * INTO #tmpNetRecords FROM [Phase4_FinalWork].[Working]
    UPDATE #tmpNetRecords set Preferred_Language = 'English' where Preferred_Language is null
 
    CREATE UNIQUE CLUSTERED INDEX IX_tmpNetRecords_SeqNumber ON #tmpNetRecords (SeqNumber);
 
    SELECT LEFT(DB_NAME(),5)+' - Records: '+cast(COUNT(1) as varchar(max)) AS [tmpNetRecords] FROM #tmpNetRecords
  END
END
 
PRINT 'NOTICE: Script stopped to avoid running entire thing'
RETURN
 
-- ******* SECTION 1 - Print Components ******* --
  BEGIN --BEGINS SECTION 1, ENDS 867
 
    /* COMPONENTS QC */
    BEGIN
      --Double Quotes (") in DATA:
      SELECT 'Double Quotes (") in DATA' as Issue, * from vwCheckDoubleQuotes
 
      -- Unknown / Deceased / Anonymous / TEST in Components, Remove any matching records before Merge Purge report
      ;WITH Haystack AS (
        SELECT
          t.SeqNumber, t.Primary_ID, t.Preferred_Language, t.Primary_Addressee, t.VariableContent10, t.Primary_Org_Name,
          t.VariableContent9, t.Primary_Salutation, t.VariableContent1, t.Primary_Title_1,
          CONCAT_WS('|',
            t.Primary_Addressee, t.Primary_Salutation, t.VariableContent10, t.Primary_Org_Name, t.VariableContent9,
            t.VariableContent1, t.Primary_Title_1, t.Primary_First_Name, t.Primary_Middle_Name, t.Primary_Last_Name,
            t.Spouse_Title_1, t.Spouse_First_Name, t.Spouse_Middle_Name, t.Spouse_Last_Name,
            t.Contact_Title_1, t.Contact_First_Name, t.Contact_Middle_Name, t.Contact_Last_Name
          ) AS SearchText
        FROM #tmpNetRecords t
      )
      SELECT DISTINCT
        'Unknown / Deceased / Anonymous / TEST in Components' AS Issue,
        BT.Term AS BannedTerm,
        H.SeqNumber, H.Primary_ID, H.Preferred_Language, H.Primary_Addressee, H.VariableContent10, H.Primary_Org_Name,
        H.VariableContent9, H.Primary_Salutation, H.VariableContent1, H.Primary_Title_1
      FROM Haystack H
      INNER JOIN [_Master_].dbo.tblBannedTerms BT ON H.SearchText LIKE '%' + BT.Term + '%'
      ORDER BY Primary_Org_Name, Primary_Addressee;
 
      -- Check for control characters in the printable fields (or name components) 
      ;WITH Tally AS (
        SELECT number AS IndexPlacement
        FROM master..spt_values
        WHERE type = 'P' AND number BETWEEN 1 AND 1000
      )
      SELECT
        e.Seqnumber,
        e.Primary_ID,
        e.Preferred_Language,
        CheckedFields.HeaderName AS BadValueColumn,
        CONVERT(varchar(254), CheckedFields.fieldValue) AS BadValue,
        CharacterCheck.[value] AS [CHAR],
        ASCII(CharacterCheck.[value]) AS [ASCII]
      FROM #tmpNetRecords AS e
      CROSS APPLY (
        VALUES
          ('Primary_Addressee', e.Primary_Addressee),
          ('VariableContent10', e.VariableContent10),
          ('Primary_Org_Name', e.Primary_Org_Name),
          ('VariableContent9', e.VariableContent9),
          ('Contact_Position', e.Contact_Position),
          ('Primary_Salutation', e.Primary_Salutation),
          ('Primary_Title_1', e.Primary_Title_1),
          ('Primary_First_Name', e.Primary_First_Name),
          ('Primary_Middle_Name', e.Primary_Middle_Name),
          ('Primary_Last_Name', e.Primary_Last_Name),
          ('Spouse_Title_1', e.Spouse_Title_1),
          ('Spouse_First_Name', e.Spouse_First_Name),
          ('Spouse_Middle_Name', e.Spouse_Middle_Name),
          ('Spouse_Last_Name', e.Spouse_Last_Name),
          ('Preferred_Addrline1', e.Preferred_Addrline1),
          ('Preferred_Addrline2', e.Preferred_Addrline2),
          ('Preferred_Addrline3', e.Preferred_Addrline3),
          ('Preferred_Addrline4', e.Preferred_Addrline4),
          ('Preferred_Addrline5', e.Preferred_Addrline5),
          ('Preferred_City', e.Preferred_City),
          ('Preferred_ProvinceState', e.Preferred_ProvinceState),
          ('Preferred_Postal_Code', e.Preferred_Postal_Code),
          ('Preferred_Country', e.Preferred_Country),
          ('Segment', e.Segment),
          ('DonationMatrix', e.DonationMatrix)
      ) AS CheckedFields(HeaderName, fieldValue)
      CROSS APPLY (SELECT LEN(CheckedFields.fieldValue) AS fieldLengh) AS StringLength
      INNER JOIN Tally AS IndexOfChar ON IndexOfChar.IndexPlacement <= StringLength.fieldLengh
      CROSS APPLY (SELECT SUBSTRING(CheckedFields.fieldValue, IndexOfChar.IndexPlacement, 1) AS [value]) AS CharacterCheck
      WHERE (ASCII(CharacterCheck.[value]) < 32 OR ASCII(CharacterCheck.[value]) BETWEEN 127 AND 191)
      ORDER BY e.Primary_ID;
 
      --Check common errors in print fields
      BEGIN
      --check for incorrect punctuation in selected field --Primary_Addressee
        SELECT 
        'Punctuation - Addressee' AS Issue,t.SeqNumber, t.Primary_ID, t.Preferred_Language, 
        t.Primary_Addressee,dbo.fnInitCap(t.Primary_Addressee) AS [Suggested Correction], 
        t.VariableContent10, t.Primary_Org_Name, t.VariableContent9, t.Primary_Salutation,
        t.VariableContent1, t.VariableContent2,t.Primary_Title_1,
        t.Primary_First_Name, t.Primary_Middle_Name, t.Primary_Last_Name,t.Spouse_Title_1, t.Spouse_First_Name, t.Spouse_Middle_Name, t.Spouse_Last_Name
        FROM #tmpNetRecords t
        WHERE EXISTS (
          SELECT 1
          FROM #tmpNetRecords w
          CROSS APPLY STRING_SPLIT(w.Primary_Addressee, ' ') s
          CROSS APPLY (SELECT REPLACE(REPLACE(s.value, '.', ''), ' ', '') AS CleanValue) c
          WHERE w.SeqNumber = t.SeqNumber
            AND LEN(s.value) > 0
            AND LEN(c.CleanValue) > 2
            AND s.value COLLATE Latin1_General_CS_AS NOT IN ('and','et')
            AND s.value NOT IN ( 'van','dela','der','von','des','dos','den','del','III','II','jcm')
            AND (
              s.value COLLATE Latin1_General_CS_AS = UPPER(s.value) COLLATE Latin1_General_CS_AS
              OR s.value COLLATE Latin1_General_CS_AS = LOWER(s.value) COLLATE Latin1_General_CS_AS
            )
        ) ORDER BY SeqNumber
 
        /*-- APPLY the correction suggested
        UPDATE T SET T.Primary_Addressee = dbo.fnInitCap(T.Primary_Addressee)
        FROM P4W T
        WHERE EXISTS (
          SELECT 1
          FROM P4W w
          CROSS APPLY STRING_SPLIT(w.Primary_Addressee, ' ') s
          CROSS APPLY (SELECT REPLACE(REPLACE(s.value, '.', ''), ' ', '') AS CleanValue) c
          WHERE w.SeqNumber = t.SeqNumber
            AND LEN(s.value) > 0
            AND LEN(c.CleanValue) > 2
            AND s.value COLLATE Latin1_General_CS_AS NOT IN ('and','et')
            AND s.value NOT IN ( 'van','dela','der','von','des','dos','den','del','III','II','jcm')
            AND (
              s.value COLLATE Latin1_General_CS_AS = UPPER(s.value) COLLATE Latin1_General_CS_AS
              OR s.value COLLATE Latin1_General_CS_AS = LOWER(s.value) COLLATE Latin1_General_CS_AS
            )
        ) 
        */
 
      --check for incorrect punctuation in selected field --Primary_Salutation
        SELECT 'Punctuation - Salutation' as Issue, SeqNumber, Primary_ID, Preferred_Language, 
             Primary_Salutation,dbo.fnInitCap(Primary_Salutation) as [Suggested Correction], VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation,
             VariableContent1, VariableContent2,
             Primary_Title_1, Primary_First_Name, Primary_Middle_Name, Primary_Last_Name,
             Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name  FROM #tmpNetRecords WHERE SeqNumber in (
        SELECT w.SeqNumber FROM #tmpNetRecords w
        CROSS APPLY string_split(W.Primary_Salutation,' ')--selected field
        WHERE REPLACE(REPLACE(value,'and','&'),'et','&') not like '&' 
        AND LEN(value)>0
        AND ((value COLLATE Latin1_General_CS_AS = UPPER(value) COLLATE Latin1_General_CS_AS
        and len(REPLACE(REPLACE(value, '.', ''), ' ', '')) > 2) or (value COLLATE Latin1_General_CS_AS = LOWER(value) COLLATE Latin1_General_CS_AS and len(REPLACE(REPLACE(value, '.', ''), ' ', '')) > 2))
        and value NOT IN ( 'van','dela','der','von','des','dos','den','del','III','II','jcm')
      ) ORDER BY SeqNumber
 
      --check for any repeating CONSECUTIVE words in selected field --Primary_Addressee
        SELECT 'Repeating (Consecutive) - Addressee' as Issue, SeqNumber, Primary_ID, Preferred_Language, 
             Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation,
             VariableContent1, VariableContent2,
             Primary_Title_1, Primary_First_Name, Primary_Middle_Name, Primary_Last_Name,
             Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name,
             CleansingStatus  FROM #tmpNetRecords WHERE SeqNumber in (
        SELECT SeqNumber FROM (
          SELECT w.SeqNumber,value as [word], 
          CASE WHEN LAG(value,1,0) OVER (ORDER BY (SELECT null)) = value AND LAG(SeqNumber,1,0) OVER (ORDER BY (SELECT null)) = SeqNumber THEN 1 ELSE 0 END as [repeated] 
          FROM #tmpNetRecords w
          CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(W.Primary_Addressee,'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),' ')--selected field
          --WHERE REPLACE(value,'and','&') not like '&'
        ) X WHERE REPEATED = 1
      ) ORDER BY SeqNumber
 
      --check for any repeating CONSECUTIVE words in selected field --Primary_Salutation
        SELECT 'Repeating (Consecutive) - Salutation' as Issue, SeqNumber, Primary_ID, Preferred_Language, 
             Primary_Salutation, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Addressee,
             VariableContent1, VariableContent2,
             Primary_Title_1, Primary_First_Name, Primary_Middle_Name, Primary_Last_Name,
             Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name,
             CleansingStatus FROM #tmpNetRecords WHERE SeqNumber in (
        SELECT SeqNumber FROM (
          SELECT w.SeqNumber,value as [word], 
          CASE WHEN LAG(value,1,0) OVER (ORDER BY (SELECT null)) = value AND LAG(SeqNumber,1,0) OVER (ORDER BY (SELECT null)) = SeqNumber THEN 1 ELSE 0 END as [repeated] 
          FROM #tmpNetRecords w
          CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(W.Primary_Salutation,'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),' ')--selected field
          --WHERE REPLACE(value,'and','&') not like '&'
        ) X WHERE REPEATED = 1
      ) ORDER BY SeqNumber
 
      --check for any repeating words in selected field --Primary_Addressee
        SELECT 'Repeating - Addressee' as Issue, SeqNumber, Primary_ID, Preferred_Language, 
          Primary_Addressee,primary_salutation,primary_First_name,Spouse_First_Name,primary_Last_name,Spouse_Last_Name  FROM #tmpNetRecords WHERE SeqNumber in (
        SELECT w.SeqNumber FROM #tmpNetRecords w
        CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(W.Primary_Addressee,'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),'  ',' '),' ')--selected field
        WHERE REPLACE(REPLACE(value,'and','&'),'et','&') not like '&' 
        AND value not like Primary_Last_Name -- For addressee with dual names
        AND value not like Spouse_Last_Name -- For addressee with dual names
        GROUP BY VALUE,w.SeqNumber
        HAVING COUNT(w.SeqNumber) >1
      ) ORDER BY SeqNumber
 
      --check for any repeating words in selected field --Primary_Salutation
        SELECT 'Repeating - Salutation' as Issue, SeqNumber, Primary_ID, Preferred_Language, 
          Primary_Salutation,Primary_Addressee,primary_First_name,Spouse_First_Name,primary_Last_name,Spouse_Last_Name FROM #tmpNetRecords WHERE SeqNumber in (
          SELECT w.SeqNumber FROM #tmpNetRecords w
          CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(trim(W.Primary_Salutation),'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),'  ',' '),' ')--selected field
          WHERE REPLACE(REPLACE(value,'and','&'),'et','&') not like '&'  
          AND value not like Primary_Last_Name -- For addressee with dual names
          AND value not like Spouse_Last_Name -- For addressee with dual names
          GROUP BY VALUE,w.SeqNumber
          HAVING COUNT(w.SeqNumber) >1
        ) ORDER BY len(Primary_Salutation)
      END
 
      -- Invalid Characters / \ .. in Primary_Addressee, Primary_Org_Name OR Primary_Salutation
      SELECT
        'Invalid Characters / \ .. in Primary_Addressee' AS Issue,
        SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name,
        VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1,
        Primary_First_Name, Primary_Middle_Name, Primary_Last_Name,
        Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE
        Primary_Addressee  LIKE '%[/\`*?]%' OR Primary_Addressee  LIKE '%.[-.]%' OR
        Primary_Salutation LIKE '%[/\`*?]%' OR Primary_Salutation LIKE '%.[-.]%' OR
        Primary_Org_Name   LIKE '%[`*?]%'   OR Primary_Org_Name   LIKE '%..%'        OR
        VariableContent9   LIKE '%?%'           OR VariableContent9   LIKE '%..%'        OR
        VariableContent10  LIKE '%?%'           OR VariableContent10  LIKE '%..%';
 
      -- Non-standard titles
      SELECT 'Non-standard titles' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE REPLACE(REPLACE(REPLACE(Primary_Title_1, '.', ''),' and ',' & '),' et ',' & ') not in (
      'Mr', 'Mrs', 'Ms', 'Miss',
      'Dr', 'Doctor', 'Prof', 'Professor', 'Rev','Reverend',
      'M', 'Mme', 'Monsieur', 'Madame', 'Mlle',
      'Mr & Mrs', 'Dr & Mrs'
      )
      ORDER BY Primary_Title_1, Primary_Addressee
 
      -- Check for stray "Mc" in components, Remove space in components/print fields
      SELECT 'Check for stray "Mc" in components' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Middle_Name like '%M C%'
      OR Primary_Addressee LIKE '% Mc [A-Z]%'
      OR VariableContent10 LIKE '% Mc [A-Z]%'
      OR Primary_Salutation LIKE '% Mc [A-Z]%'
      OR Primary_Last_Name LIKE '%Mc [A-Z]%'
      OR Primary_First_Name LIKE '%Mc [A-Z]%'
 
      -- Check records WHERE First Name OR Last Name includes Middle Name Initial OR Middle Name
      SELECT 'First Name OR Last Name includes Middle Name Initial OR Middle Name' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE REPLACE(Primary_First_Name,' ','') like REPLACE(Primary_Middle_Name,' ','') OR
      right(REPLACE(Primary_First_Name,'.',''), len(REPLACE(Primary_Middle_Name,'.','')) + 1) = ' ' + REPLACE(Primary_Middle_Name,'.','') OR
      left(REPLACE(Primary_Last_Name,'.',''),  len(REPLACE(Primary_Middle_Name,'.','')) + 1) = REPLACE(Primary_Middle_Name,'.','') + ' ' 
      ORDER BY Primary_Org_Name, Primary_Addressee
 
      -- Check VariableContent10  
      SELECT 'Check VariableContent10' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE (len(Spouse_First_Name) > 2 
        and VariableContent10 <> REPLACE(REPLACE(Spouse_Title_1,'Ms.', 'Ms'), '&', 'and') + ' ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name
        and VariableContent10 <> REPLACE(Spouse_Title_1, '&', 'and') + ' ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name
        and VariableContent10 <> Spouse_Title_1  + ' ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name)
        and 
          (Spouse_Title_1 not in ('Dr', 'Mr', 'Mrs', 'Ms') and 
            VariableContent10 <> Spouse_Title_1  + '. ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name)
      or ((len(Spouse_First_Name) = 2 and right(Spouse_First_Name,1)='.' or len(Spouse_First_Name) = 1)
          and VariableContent10 <> REPLACE(REPLACE(Spouse_Title_1,'Ms.', 'Ms'), '&' , 'and') + ' ' + Spouse_First_Name + Spouse_Middle_Name + ' ' + Spouse_Last_Name
          and VariableContent10 <> REPLACE(REPLACE(Spouse_Title_1,'Ms.', 'Ms'), '&' , 'and') + ' ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name
          and VariableContent10 <> REPLACE(Spouse_Title_1, '&' , 'and') + ' ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name
          and VariableContent10 <> Spouse_Title_1 + ' ' + REPLACE(Spouse_First_Name, '.', '') + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name
          and VariableContent10 <> Spouse_Title_1 + ' ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name)
            and 
          (Spouse_Title_1 not in ('Dr', 'Mr', 'Mrs', 'Ms') and 
            VariableContent10 <> Spouse_Title_1  + '. ' + Spouse_First_Name + ' ' + Spouse_Middle_Name + ' ' + Spouse_Last_Name)
 
      -- Same First and Last Name (or one contained in the other)
      SELECT 'Same First and Last Name (or one contained in the other)' as Issue, W4.SeqNumber, W4.Primary_ID, W4.Preferred_Language, Primary_Addressee, VariableContent10, Primary_Salutation, VariableContent1, Primary_Org_Name, VariableContent9, Primary_First_Name, Primary_Last_Name, FirstNames, Lastname, CleansingStatus
      FROM #tmpNetRecords W4 
      LEFT JOIN [Phase1_Cleansing].NameSplit_Output N 
      ON N.[SeqNumber] = W4.[SeqNumber]
      WHERE Primary_Addressee is NOT null 
      AND Lastname <> ''
      AND len(FirstNames) > 1
      AND (FirstNames = Lastname OR
        FirstNames like '%' + LastName+ ' %' OR
        FirstNames like '% ' + LastName+ '%' OR
        LastName like '%' + FirstNames + ' %' OR
        LastName like '% ' + FirstNames + '%')
 
      -- Check Print Fields that should not have numerical values
      SELECT 'Numerical values in print fields' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee like '%[0-9]%' OR VariableContent10 like '%[0-9]%' OR Primary_Salutation like '%[0-9]%' OR VariableContent1 like '%[0-9]%'
 
      -- Titles without punctuation, correct by adding punctuation
      SELECT 'Titles without punctuation' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee LIKE 'Mrs %' OR Primary_Addressee LIKE '% Mrs %' OR
      Primary_Addressee LIKE 'Mr %' OR Primary_Addressee LIKE '% Mr %' OR
      Primary_Addressee LIKE 'Dr %' OR Primary_Addressee LIKE '% Dr %' OR
      Primary_Addressee LIKE 'Rev %' OR Primary_Addressee LIKE '% Rev %' OR
      Primary_Salutation LIKE 'Mrs %' OR Primary_Salutation LIKE '% Mrs %' OR
      Primary_Salutation LIKE 'Mr %' OR Primary_Salutation LIKE '% Mr %' OR
      Primary_Salutation LIKE 'Dr %' OR Primary_Salutation LIKE '% Dr %' OR
      Primary_Salutation LIKE 'Rev %' OR Primary_Salutation LIKE '% Rev %'
 
      -- Incorrect Spaces after Title
      SELECT 'Incorrect Spaces after Title' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee like trim(Primary_Title_1)+'.[a-z]%' OR
      Primary_Addressee like '%Mrs.[a-z]%' OR
      Primary_Addressee like '%Mr.[a-z]%' OR
      Primary_Addressee like '%Dr.[a-z]%' OR
      Primary_Addressee like '%Rev.[a-z]%' OR
      VariableContent10 like trim(Primary_Title_1)+'.[a-z]%' OR
      VariableContent10 like '%Mrs.[a-z]%' OR
      VariableContent10 like '%Mr.[a-z]%' OR
      VariableContent10 like '%Dr.[a-z]%' OR
      VariableContent10 like '%Rev.[a-z]%' OR
      Primary_Salutation like trim(Primary_Title_1)+'.[a-z]%' OR
      Primary_Salutation like '%Mrs.[a-z]%' OR
      Primary_Salutation like '%Mr.[a-z]%' OR
      Primary_Salutation like '%Dr.[a-z]%' OR
      Primary_Salutation like '%Rev.[a-z]%'
 
      -- Incorrect punctuation
      SELECT 'Incorrect punctuation' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee LIKE '%[a-z].[a-z][a-z]%' OR 
      VariableContent10 LIKE '%[a-z].[a-z][a-z]%' OR 
      Primary_Salutation LIKE '%[a-z].[a-z][a-z]%'OR 
      VariableContent1 LIKE '%[a-z].[a-z][a-z]%'
 
      -- Check Double Titles in Primary_Addressee / Primary_Salutation
      SELECT 'Check Double Titles' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name,Contact_Title_1,Contact_First_Name,Contact_Middle_Name,Contact_Last_Name CleansingStatus
      FROM #tmpNetRecords
      WHERE ( (Primary_Addressee like '%'+Primary_Title_1+'%'+Primary_Title_1+'%' AND Primary_Title_1 <> Spouse_Title_1)
      OR (Primary_Addressee like '%'+Spouse_Title_1+'%'+Spouse_Title_1+'%' AND Primary_Title_1 <> Spouse_Title_1)
      OR Primary_Addressee like '%'+Contact_Title_1+'%'+Contact_Title_1+'%'
      OR (REPLACE(Primary_Salutation, '& Mrs.', '') like '%'+Primary_Title_1+'%'+Primary_Title_1+'%' AND Primary_Title_1 <> Spouse_Title_1)
      OR (REPLACE(Primary_Salutation, '& Mrs.', '') like '%'+Spouse_Title_1+'%'+Spouse_Title_1+'%' AND Primary_Title_1 <> Spouse_Title_1)
      OR REPLACE(Primary_Salutation, '& Mrs.', '') like '%'+Contact_Title_1+'%'+Contact_Title_1+'%')
 
      -- Primary components = Spouse components
      SELECT 'Primary components = Spouse components' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Salutation, Primary_Title_1, Primary_First_Name, Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_First_Name = Spouse_First_Name AND Primary_Last_Name = Spouse_Last_Name AND ISNULL(Primary_Title_1,'') = ISNULL(Spouse_Title_1,'')
 
      -- Check LEN of all fields
      SELECT 'Check LEN of all fields' as Issue, SeqNumber, Primary_ID, Preferred_Language,
      [Primary_Addressee], len([Primary_Addressee]) as [Primary_Addressee_Length],
      [VariableContent10], len([VariableContent10]) as [VariableContent10_Length],
      [Primary_Org_Name], len([Primary_Org_Name]) as [Primary_Org_Name_Length],
      [VariableContent9], len([VariableContent9]) as [VariableContent9_Length], 
      CleansingStatus
      FROM #tmpNetRecords
      WHERE len([Primary_Addressee]) > 46
      OR len(isnull([VariableContent10], '')) > 46
      OR len(isnull([Primary_Org_Name], '')) > 46
      OR len(isnull([VariableContent9],'')) > 46
 
      -- Check shortest Primary_Addressee / Primary_Org_Name / Primary_Salutation
      BEGIN
        -- Primary_Addressee
        SELECT top 5 'shortest Primary_Addressee' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, Primary_Org_Name, Primary_Salutation, VariableContent1 FROM #tmpNetRecords
        WHERE Primary_Addressee IS NOT NULL
        ORDER BY LEN(Primary_Addressee) ASC
 
        -- Primary_Org_Name
        SELECT top 5'shortest Primary_Org_Name' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Key_Indicator, Primary_Addressee, Primary_Org_Name, Primary_Salutation, VariableContent1 FROM #tmpNetRecords
        WHERE Primary_Org_Name IS NOT NULL
        ORDER BY LEN(Primary_Org_Name) ASC
 
        -- Primary_Salutation
        SELECT top 5 'shortest Primary_Salutation' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, Primary_Org_Name, Primary_Salutation, VariableContent1 FROM #tmpNetRecords
        WHERE isnull(Primary_Salutation, '') not in ('', 'Friend', 'Friends')
        ORDER BY LEN(Primary_Salutation) ASC
 
        -- Check Orgs with less than 10 length
        SELECT 'Orgs with less than 10 length' as Issue, SeqNumber, Primary_ID, Preferred_Language, Priority, Segment, Primary_Key_Indicator, Primary_Addressee, Primary_Org_Name, Primary_Salutation, VariableContent1 FROM #tmpNetRecords
        WHERE Primary_Org_Name IS NOT NULL and len(Primary_Org_Name) < 10
        ORDER BY Len(Primary_Org_Name) 
      END
      -- Check for empty string in Print fields (Repository turns NULL's into empty string sometimes)
      SELECT 'Empty string in Print fields' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee = '' OR VariableContent10 = '' OR Primary_Org_Name = '' OR VariableContent9 = '' OR Primary_Salutation = '' OR VariableContent1 = ''
 
      -- Double check casing of NAB name fields
      SELECT 'Casing of NAB' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Key_Indicator, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9,
      Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5
      FROM #tmpNetRecords
      WHERE (Primary_Org_Name IS NOT NULL AND LEFT(ISNULL(Primary_Org_Name, ''), 3) NOT IN ('c/o', 'o/a', 'a/s', 'dba') AND LEFT(ISNULL(Primary_Org_Name, ''), 1) NOT LIKE '[A-ZÉÈ0-9]' COLLATE Latin1_General_BIN)
      OR (VariableContent9 IS NOT NULL AND LEFT(ISNULL(VariableContent9, ''), 3) NOT IN ('c/o', 'o/a', 'a/s', 'dba') AND LEFT(ISNULL(VariableContent9, ''), 1) NOT LIKE '[A-ZÉÈ0-9]' COLLATE Latin1_General_BIN)
      OR (Primary_Addressee IS NOT NULL AND LEFT(ISNULL(Primary_Addressee, ''), 1) NOT LIKE '[A-ZÉÈ]' COLLATE Latin1_General_BIN)
      OR (VariableContent10 IS NOT NULL AND LEFT(ISNULL(VariableContent10, ''), 3) NOT IN ('c/o', 'o/a', 'a/s', 'dba') AND LEFT(ISNULL(VariableContent10, ''), 1) NOT LIKE '[A-ZÉÈ]' COLLATE Latin1_General_BIN)
 
      -- Check that the components are proper cased
      SELECT 'Components casing' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE 
        (
          ((Primary_First_Name COLLATE Latin1_General_BIN = LOWER(Primary_First_Name) COLLATE Latin1_General_BIN) and (len(REPLACE(REPLACE(Primary_First_Name, '.', ''), ' ', '')) >= 2))
          OR
          ((Primary_Last_Name COLLATE Latin1_General_BIN = LOWER(Primary_Last_Name) COLLATE Latin1_General_BIN) and (len(REPLACE(REPLACE(Primary_Last_Name, '.', ''), ' ', '')) >= 2))
        )
        or
        (
          ((Primary_First_Name COLLATE Latin1_General_BIN = UPPER(Primary_First_Name) COLLATE Latin1_General_BIN)  and (len(REPLACE(REPLACE(Primary_First_Name, '.', ''), ' ', '')) >= 2)/* AND DBO.StripInitials(Primary_First_Name) IS NOT NULL*/) 
          OR
          ((Primary_Last_Name COLLATE Latin1_General_BIN = UPPER(Primary_Last_Name) COLLATE Latin1_General_BIN) and (len(REPLACE(REPLACE(Primary_Last_Name, '.', ''), ' ', '')) >= 2)/*  AND DBO.StripInitials(Primary_Last_Name) IS NOT NULL*/)
        )
 
      -- Fix components 
      /*
        update Phase4_FinalWork.Working
        set Primary_First_Name = dbo.fnInitCap(Primary_First_Name)
        WHERE 
        ((Primary_First_Name COLLATE Latin1_General_BIN = LOWER(Primary_First_Name) COLLATE Latin1_General_BIN and len(REPLACE(REPLACE(Primary_First_Name, '.', ''), ' ', '')) >= 2)
        OR (Primary_First_Name COLLATE Latin1_General_BIN = UPPER(Primary_First_Name) COLLATE Latin1_General_BIN and len(REPLACE(REPLACE(Primary_First_Name, '.', ''), ' ', '')) >= 2))
 
        update Phase4_FinalWork.Working
        set Primary_Middle_Name = dbo.fnInitCap(Primary_Middle_Name)
        WHERE 
        ((Primary_Middle_Name COLLATE Latin1_General_BIN = LOWER(Primary_Middle_Name) COLLATE Latin1_General_BIN and len(REPLACE(REPLACE(Primary_Middle_Name, '.', ''), ' ', '')) >= 2)
        OR (Primary_Middle_Name COLLATE Latin1_General_BIN = UPPER(Primary_Middle_Name) COLLATE Latin1_General_BIN and len(REPLACE(REPLACE(Primary_Middle_Name, '.', ''), ' ', '')) >= 2))
 
        update Phase4_FinalWork.Working
        set Primary_Last_Name = dbo.fnInitCap(Primary_Last_Name)
        WHERE 
        ((Primary_Last_Name COLLATE Latin1_General_BIN = LOWER(Primary_Last_Name) COLLATE Latin1_General_BIN and len(REPLACE(REPLACE(Primary_Last_Name, '.', ''), ' ', '')) >= 2)
        OR (Primary_Last_Name COLLATE Latin1_General_BIN = UPPER(Primary_Last_Name) COLLATE Latin1_General_BIN and len(REPLACE(REPLACE(Primary_Last_Name, '.', ''), ' ', '')) >= 2))
        AND Primary_Last_Name not like 'Mc[A-Z]%'  COLLATE Latin1_General_BIN  AND  Primary_Last_Name not like 'Mac[A-Z]%'  COLLATE Latin1_General_BIN
      */
    END
 
    /* ADDRESSEE QC */
    BEGIN
      -- Check all words in Primary_Addressee for upper/lower/non-AZ - check top few rows and very bottom
      BEGIN
        declare @maxCount as int = (SELECT MAX(dbo.getwordCOUNT(Primary_Addressee,' ')) FROM #tmpNetRecords)
        declare @CurCount as int = 1
        DROP TABLE IF EXISTS #tempFieldWords
        create table #tempFieldWords (Field_Words nvarchar(max))
 
        WHILE @CurCount <= @maxCount
        BEGIN
          Insert Into #tempFieldWords SELECT dbo.GETWORDNUM(Primary_Addressee, @CurCount, ' ') AS Field_Words FROM #tmpNetRecords
          set @CurCount = @CurCount+1
        END
 
        SELECT Field_Words, COUNT(*) AS qty FROM #tempFieldWords
        WHERE Field_Words not like '[A-Z]' COLLATE Latin1_General_BIN
        AND Field_Words not like '[A-Z].' COLLATE Latin1_General_BIN
        and nullif(Field_Words,'') is not null
        GROUP BY Field_Words 
        --ORDER BY RIGHT(Field_Words,1) COLLATE Latin1_General_BIN
        ORDER BY Field_Words COLLATE Latin1_General_BIN
      END
 
      -- Check Primary_Addressee VS components
      SELECT 'Addressee VS components' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE (
      (len(Primary_First_Name) > 2 
      and Primary_Addressee <> REPLACE(REPLACE(Primary_Title_1,'Ms.', 'Ms'), '&', 'and') + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name
      and Primary_Addressee <> REPLACE(Primary_Title_1, '&', 'and') + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name
      and Primary_Addressee <> Primary_Title_1  + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name)
      and (len(Primary_Middle_Name) > 2 or Primary_Addressee <> Primary_Title_1  + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + '. ' + Primary_Last_Name)
      and 
      (REPLACE(Primary_Title_1,'.','') not in ('Doctor', 'Dr', 'Mr', 'Mrs', 'Ms') or 
      (Primary_Addressee <> REPLACE(REPLACE(Primary_Title_1,'.',''), 'Doctor', 'Dr')  + '. ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name and
      Primary_Addressee <> REPLACE(REPLACE(Primary_Title_1,'.',''), 'Doctor', 'Dr')  + '. ' + Primary_First_Name + ' ' + Primary_Last_Name)
      )
      and (REPLACE(Primary_Title_1,'.','') not in ('Reverend', 'Honourable', 'Madame', 'Monsieur', 'Miss') or 
      (Primary_Addressee <> Primary_Title_1 + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name and
      Primary_Addressee <> Primary_Title_1 + ' ' + + Primary_First_Name + ' ' + Primary_Last_Name)
      )
      or ((len(Primary_First_Name) = 2 and right(Primary_First_Name,1)='.' or len(Primary_First_Name) = 1)
      and Primary_Addressee <> REPLACE(REPLACE(Primary_Title_1,'Ms.', 'Ms'), '&' , 'and') + ' ' + Primary_First_Name + Primary_Middle_Name + ' ' + Primary_Last_Name
      and Primary_Addressee <> REPLACE(REPLACE(Primary_Title_1,'Ms.', 'Ms'), '&' , 'and') + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name
      and Primary_Addressee <> REPLACE(Primary_Title_1, '&' , 'and') + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name
      and Primary_Addressee <> Primary_Title_1 + ' ' + REPLACE(Primary_First_Name, '.', '') + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name
      and Primary_Addressee <> Primary_Title_1 + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name)
      and 
      (REPLACE(Primary_Title_1,'.','') not in ('Doctor', 'Dr', 'Mr', 'Mrs', 'Ms') or 
      (Primary_Addressee <> REPLACE(REPLACE(Primary_Title_1,'.',''), 'Doctor', 'Dr')  + '. ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name and
      Primary_Addressee <> REPLACE(REPLACE(Primary_Title_1,'.',''), 'Doctor', 'Dr')  + '. ' + Primary_First_Name + ' ' + Primary_Last_Name)
      )
      and (REPLACE(Primary_Title_1,'.','') not in ('Reverend', 'Honourable', 'Madame', 'Monsieur', 'Miss') or 
      (Primary_Addressee <> Primary_Title_1 + ' ' + Primary_First_Name + ' ' + Primary_Middle_Name + ' ' + Primary_Last_Name and
      Primary_Addressee <> Primary_Title_1 + ' ' + + Primary_First_Name + ' ' + Primary_Last_Name)
      )
      )
      ORDER BY /* CleansingStatus, */ Primary_Addressee
 
      -- Check Primary_Addressee / Primary_Org_Name empty strings
      SELECT 'Addressee/Org empty strings' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE (Primary_Addressee = '' OR Primary_Addressee IS NULL) AND (Primary_Org_Name IS NULL OR Primary_Org_Name = '')
 
      -- Check Primary_Addressee Equals Primary_Org_Name
      SELECT 'Addressee Equals Org' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee = Primary_Org_Name
 
      -- Check for Primary_Org_Name in Primary_Addressee
      SELECT 'Org in Addressee' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE left(Primary_Addressee, 5) = left(Primary_Org_Name, 5)
      AND isnull(Primary_Org_Name,'') not like '%Professional Corporation' AND isnull(VariableContent9,'') not like '%Professional Corporation'
      AND REPLACE(isnull(Primary_Org_Name,''), '', '.') not like '%Professional Corp' AND isnull(REPLACE(VariableContent9, '.', ''),'') not like '%Professional Corp'
 
      -- Check Primary_Addressee that "the" was not removed FROM name components 
      SELECT 'Addressee components contain "the"' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE (Primary_Middle_Name LIKE '%the %' OR
      Primary_First_Name LIKE '%the %' OR
      Primary_Last_Name LIKE '%the %')
      AND Primary_Addressee not like '%the %'
      AND (VariableContent10 not like '%the %' OR VariableContent10 IS NULL)
 
      -- Check that Primary_Addressee & Primary_Salutation match
      SELECT 'Addressee & Salutation do not match' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, variablecontent10, Primary_Salutation, Primary_Title_1, Primary_First_Name, Primary_Middle_Name, Primary_Last_Name,
        VariableContent1,TRIM(REPLACE(Primary_Salutation, Primary_Title_1, '')) as [Title-less Salutation],CleansingStatus
      FROM #tmpNetRecords
      WHERE left(Primary_Salutation,6) not in ('Friend', 'Suppor') -- for NCC
        and Primary_Addressee not like '%' + rtrim(ltrim(substring(Primary_Salutation, len(isnull(Primary_Title_1,'')) + 1, 999))) + '%'
        and Primary_Addressee not like '%' + rtrim(ltrim(REPLACE(Primary_Salutation, REPLACE(Primary_Title_1,'.',''), ''))) + '%'
        and Primary_Addressee not like '%' + rtrim(ltrim(REPLACE(Primary_Salutation, (REPLACE(REPLACE(REPLACE(REPLACE(Primary_Title_1, 'Doctor', 'Dr'), 'Docteur', 'Dr'), 'Reverend', 'Rev'), 'The Rev', 'Rev') + '.'), ''))) + '%'
        and (Primary_Salutation not like '% and %' and Primary_Salutation not like '% et %' and Primary_Salutation not like '% & %' OR 
          Primary_Addressee not like '%' + left(rtrim(ltrim(REPLACE(Primary_Salutation, Primary_Title_1, ''))), patindex('% and %', rtrim(ltrim(REPLACE(Primary_Salutation, Primary_Title_1, ''))))) and
          Primary_Addressee not like '%' + left(rtrim(ltrim(REPLACE(Primary_Salutation, Primary_Title_1, ''))), patindex('% & %', rtrim(ltrim(REPLACE(Primary_Salutation, Primary_Title_1, ''))))) and
          Primary_Addressee not like '%' + left(rtrim(ltrim(REPLACE(Primary_Salutation, Primary_Title_1, ''))), patindex('% et %', rtrim(ltrim(REPLACE(Primary_Salutation, Primary_Title_1, ''))))))
        and (isnull(left(Preferred_Language, 1),'E') <> 'F' OR (Primary_Salutation not in ('Cher ' + Primary_First_Name, 'Chère ' + Primary_First_Name, 'Bonjour')))
      ORDER BY /* CleansingStatus, */ Primary_Addressee
 
      -- Primary_Addressee or Primary_Salutation starts or ends with 'and' or '&'
      SELECT 'Addressee or Salutation starts or ends with and or &' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE left(Primary_Addressee,4) = 'and ' OR left(Primary_Salutation,4) = 'and ' OR
      left(Primary_Addressee,1) = '&' OR left(Primary_Salutation,1) = '&' OR
      right(Primary_Addressee,4) = ' and' OR right(Primary_Salutation,4) = ' and' OR
      right(Primary_Addressee,1) = '&' OR right(Primary_Salutation,1) = '&'
 
      -- Check for initialisms in Primary_Addressee
      SELECT 'Addressee Initialisms' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE LEN(REPLACE(REPLACE(Primary_Addressee,' ',''),'.','')) = 2 AND Primary_Addressee = UPPER(Primary_Addressee) COLLATE SQL_Latin1_General_CP1_CS_AS
      ORDER BY Preferred_Language
 
      -- Primary_Addressee as Friend
      SELECT 'Addressee contains Friend' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee like 'Friend%'
 
      -- Primary_Addressee One Name Only
      SELECT 'Addressee One Name Only' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Addressee not like '% %'
 
    END
 
    /* SALUTATION QC */
    BEGIN
      -- Check Primary_Salutation VS components -- ignoring for "As Provided"
      SELECT 'Primary_Salutation VS components' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE  
      ( 
        CleansingStatus <> 'As Provided' and
        isnull(Primary_Salutation, '') <> isnull(Primary_First_Name, '')
        and Primary_Salutation <> REPLACE(Primary_First_Name, ' and ', ' & ')
        and Primary_Salutation <> Primary_First_Name + isnull(' and ' + Spouse_First_Name, '')
        and Primary_Salutation <> isnull(Spouse_First_Name + ' and ', '') + Primary_First_Name
        and Primary_Salutation <> Primary_First_Name + isnull(' & ' + Spouse_First_Name, '')
        and Primary_Salutation <> isnull(Spouse_First_Name  + ' & ', '') + Primary_First_Name
        and Primary_Salutation <> isnull(Primary_Title_1 + ' ', '') + Primary_Last_Name
        and Primary_Salutation <> REPLACE(isnull(Primary_Title_1 + ' ', ''), 'Ms.', 'Ms') + Primary_Last_Name
        and Primary_Salutation <> isnull(REPLACE(REPLACE(REPLACE(Primary_Title_1, 'Doctor', 'Dr'), 'Reverend', 'Rev'), 'The Rev', 'Rev') + '. ', '') + Primary_Last_Name
        and Primary_salutation NOT LIKE dbo.stripinitials(Primary_FIRST_NAME)
        and replace(replace(Primary_salutation,' and ',' & '),' et ',' & ') NOT LIKE dbo.stripinitials(Primary_FIRST_NAME)+ ' & '+dbo.stripinitials(Primary_FIRST_NAME)
        and (Primary_Middle_Name is null OR (left(Primary_Middle_Name, 1) <> '&' and left(Primary_Middle_Name, 4) <> 'and ') OR 
          Primary_Salutation not in (
            Primary_First_Name + ' ' + Primary_Middle_Name
          )
        )
 
        and  (Primary_Last_Name <> isnull(Spouse_Last_Name, '') OR 
          Primary_Salutation not in (
            Primary_Title_1 + ' and ' + Spouse_Title_1 + ' ' + Primary_Last_Name,
            Primary_Title_1 + ' & ' + Spouse_Title_1 + ' ' + Primary_Last_Name,
            Spouse_Title_1 + ' and ' + Primary_Title_1 + ' ' + Primary_Last_Name,
            Spouse_Title_1 + ' & ' + Primary_Title_1 + ' ' + Primary_Last_Name,
            Primary_Title_1 + ' et ' + Spouse_Title_1,
            Spouse_Title_1 + ' et ' + Primary_Title_1,

            Primary_Title_1 + '. and ' + Spouse_Title_1 + '. ' + Primary_Last_Name,
            Primary_Title_1 + '. & ' + Spouse_Title_1 + '. ' + Primary_Last_Name,
            Spouse_Title_1 + '. and ' + Primary_Title_1 + '. ' + Primary_Last_Name,
            Spouse_Title_1 + '. & ' + Primary_Title_1 + '. ' + Primary_Last_Name,
            Primary_Title_1 + '. et ' + Spouse_Title_1,
            Spouse_Title_1 + '. et ' + Primary_Title_1,
 
            Primary_Title_1 + '. and ' + Spouse_Title_1 + ' ' + Primary_Last_Name,
            Primary_Title_1 + '. & ' + Spouse_Title_1 + ' ' + Primary_Last_Name,
            Spouse_Title_1 + '. and ' + Primary_Title_1 + ' ' + Primary_Last_Name,
            Spouse_Title_1 + '. & ' + Primary_Title_1 + ' ' + Primary_Last_Name,
 
            Primary_Title_1 + ' and ' + Spouse_Title_1 + '. ' + Primary_Last_Name,
            Primary_Title_1 + ' & ' + Spouse_Title_1 + '. ' + Primary_Last_Name,
            Spouse_Title_1 + ' and ' + Primary_Title_1 + '. ' + Primary_Last_Name,
            Spouse_Title_1 + ' & ' + Primary_Title_1 + '. ' + Primary_Last_Name
          )
        ) 
        and  (Primary_Salutation not in (
          'Friend',
          'Friends',
          'Friend of Nature',
          'Friends of Nature',
          'Cher ' + Primary_First_Name, 
          'Chère ' + Primary_First_Name, 
          'Cher(Chère) ' + Primary_First_Name,
          'Valued Supporter')
        )
      ) 
        OR (
          Primary_Salutation = 'Friend' and 
            REPLACE(isnull(Primary_Title_1,''),'.','') not in ('', 'Dr', 'M')
            and Spouse_Last_Name is null
            and len(REPLACE(REPLACE(Primary_Last_Name,'.',''), ' ', '')) >= 2
          )
        OR (
          Primary_Salutation = 'Friends' and (
            (Primary_Org_Name is not null AND Primary_Addressee is not null) OR 
            (Primary_Org_Name is null AND 
              REPLACE(isnull(Primary_Title_1,''),'.','') in ('Mr', 'Dr', 'Rev') AND REPLACE(isnull(Spouse_Title_1,''),'.','') in ('Dr', 'Mrs') 
              AND isnull(Primary_Title_1,'') <> isnull(Spouse_Title_1,'')
              AND isnull(Primary_Last_Name,'') = isnull(Spouse_Last_Name,'')

            )
          )
        )
        OR Primary_Title_1 = 'The Rev' and left(Primary_Salutation, 4) <> 'Rev.'
        OR left(Primary_Title_1, 4) = 'The ' and left(Primary_Title_1, 7) <> 'The Rev'
      ORDER BY /* CleansingStatus, */ Preferred_Language, Primary_Salutation, Primary_Title_1, Spouse_Title_1
 
      -- Salutation only has 1 name while first name has multiple names 
      SELECT 'Salutation missing first name parts' AS Issue, W4.SeqNumber, W4.Primary_ID, W4.Preferred_Language, W4.Primary_Addressee, W4.VariableContent10, W4.Primary_Salutation, G.Primary_Salutation as OriginalSalutation, W4.VariableContent1, W4.VariableContent2, W4.Primary_Title_1, W4.Primary_First_Name, W4.Primary_Middle_Name, W4.Primary_Last_Name, W4.Spouse_Title_1, W4.Spouse_First_Name, W4.Spouse_Middle_Name, W4.Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords W4
        JOIN [Input].GrossMailingRecords G on W4.SeqNumber = G.SeqNumber
      WHERE W4.Primary_First_Name like '% %' AND 
        W4.Primary_First_Name like '% %' AND 
        len(substring(W4.Primary_First_Name, charindex(' ', W4.Primary_First_Name), 999)) > 2 AND
        substring(W4.Primary_First_Name, charindex(' ', W4.Primary_First_Name) + 2, 1) not in (' ', '.') AND
        charindex(' ', REPLACE(W4.Primary_First_Name, '.', '')) > 2 AND
        W4.Primary_Salutation not like isnull(W4.Primary_Title_1, '#') + '%' AND
        W4.Primary_Salutation not like '% %' AND
        W4.Primary_Salutation not in ('Friend', 'Friends', 'Supporter', 'Valued Supporter')
      ORDER BY Primary_Salutation
 
      -- Salutation has multiple names (and does not start with Primary_Title_1) but first name has only 1 
      SELECT 'Salutation has multiple names' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE
      ( 
        Primary_Salutation like '% %' and Primary_First_Name not like '% %' and
        -- Primary_Middle_Name is null and -- OR (Primary_Salutation not like '%' + isnull(Primary_Middle_Name,'') + '%') and
        Primary_Salutation not like '% & %' and
        Primary_Salutation not like '% and %' and
        Primary_Salutation not like '% et %' and
        Primary_Salutation not like REPLACE(Primary_Title_1,'.','') + '%' and
        Primary_Salutation not like REPLACE(REPLACE(REPLACE(Primary_Title_1,'Doctor','Dr'), 'Reverend', 'Rev'), 'Mme', 'Madame') + '%' and
        Primary_Salutation not like 'Monsieur%' and Primary_Salutation not like 'Madame%' and
        -- isnull(CleansingStatus,'') <> 'As provided' and
        Primary_Salutation <> 'Valued Supporter' and
        Primary_Salutation <> Primary_Last_Name + ' Family' and 
        Primary_Salutation <> Primary_First_Name+' '+Primary_Last_Name
      )
      ORDER BY Preferred_Language,[Primary_Salutation]
 
      -- Salutation = First + Last (Not OK for clients that prefer first name)
      SELECT 'Salutation = First + Last' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Salutation = Primary_First_Name + ' ' + Primary_Last_Name
      ORDER BY Preferred_Language, primary_salutation
 
      -- Check Primary_Salutation just Title
      SELECT 'Salutation just Title' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Salutation = Primary_Title_1 OR Primary_Salutation = Spouse_Title_1
 
      -- Check Primary_Salutation empty strings
      SELECT 'Salutation empty strings' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Salutation = '' OR Primary_Salutation IS NULL
 
      -- Check for initialisms in Primary_Salutation Part 1
      SELECT 'Salutation initialisms' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE LEN(REPLACE(REPLACE(Primary_Salutation,' ',''),'.','')) <3 AND Primary_Salutation = UPPER(Primary_Salutation) COLLATE SQL_Latin1_General_CP1_CS_AS
 
      -- Check for initialisms in Primary_Salutation Part 2
      SELECT 'Salutation initialisms' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE (len(Primary_Salutation) <= 2 OR 
      substring(Primary_Salutation,2,1) in ('.', ' ') and (left(Primary_Salutation,2) <> 'M.' OR left(Primary_Addressee,2) <> 'M.'))
      and (Primary_Salutation not like '[AIOUE][^AIOUE]%' and Primary_Salutation not like '[^AIOUE][AIOUE]%')
      ORDER BY len(Primary_Salutation), CleansingStatus
 
      -- Check Salutation not matching VariableContent1
      SELECT 'Salutation <> VariableContent1' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Salutation NOT IN ('Friend', 'Friends', 'Friend of Nature', 'Friends of Nature','Neighbour', 'Valued Supporter', 'Supporter', 'Supporters', 'Bonjour') 
      AND ISNULL(Primary_Salutation, '') <> ISNULL(VariableContent1, '')
 
      --Check for (name in bracket) in Primary_Salutation
      SELECT 'Salutation - Verify name with brackets' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, Primary_Salutation, VariableContent1,Primary_First_Name, x.Clean_First_Name,
        '('+ x.bracketname+')' as 'Bracketed_Name',
        CASE 
          --WHEN Primary_Salutation LIKE '%' + x.bracketname + '%' AND (Primary_Salutation LIKE '% & %' or Primary_Salutation LIKE '% and %') THEN 'Maybe'
          WHEN Primary_Salutation LIKE '%' + x.bracketname + '%' + x.Clean_First_Name + '%' THEN 'Yes'
          WHEN Primary_Salutation LIKE '%' + x.Clean_First_Name + '%' + x.bracketname + '%' THEN 'Yes'
          WHEN Primary_Salutation LIKE '%(%)%' OR Primary_Salutation LIKE REPLACE(REPLACE(Primary_First_Name,'(',''),')','') THEN 'Yes'
          ELSE 'No'
        END AS 'First Name with Alias Present'
      FROM
        #tmpNetRecords
      CROSS APPLY (
        SELECT 
          CASE 
            WHEN CHARINDEX('(', Primary_Addressee) > 0 
             AND CHARINDEX(')', Primary_Addressee) > CHARINDEX('(', Primary_Addressee)
            THEN LTRIM(RTRIM(
                SUBSTRING(Primary_Addressee,
                    CHARINDEX('(', Primary_Addressee) + 1,
                    CHARINDEX(')', Primary_Addressee) - CHARINDEX('(', Primary_Addressee) - 1)
            ))
            ELSE NULL
          END AS bracketname,
 
          LTRIM(RTRIM(
          LEFT(Primary_First_Name, CHARINDEX('(', Primary_First_Name + '(') - 1) +
          SUBSTRING(
            Primary_First_Name,
            CHARINDEX(')', Primary_First_Name + ')') + 2,
            LEN(Primary_First_Name)
          )
        )) AS Clean_First_Name
      ) x
      WHERE Primary_Addressee LIKE '%(%)%'
      ORDER BY 
       'First Name with Alias Present' desc, 
       bracketname;
 
    END
    /* ORG QC */
    BEGIN
      -- Check if company contacts are being dropped during name building
      SELECT 'Company contacts are being dropped' as Issue, W4.SeqNumber, W4.Primary_ID, W4.Preferred_Language, W4.Primary_Key_Indicator, W4.Primary_Addressee, W4.VariableContent10, W4.Primary_Salutation, W4.VariableContent1, W4.Primary_Org_Name, W4.VariableContent9,W4.Preferred_Addrline1,
        W4.Primary_First_Name, I.Primary_Addressee, I.Primary_Org_Name, I.Primary_Salutation, I.Contact_Primary_Addressee, I.Contact_Primary_Salutation, I.Contact_First_Name, I.Contact_Last_Name
      FROM #tmpNetRecords AS W4
      INNER JOIN Input.GrossMailingRecords AS I ON W4.SeqNumber=I.SeqNumber
      WHERE (
        I.Primary_Key_Indicator='O' 
        AND ISNULL(W4.Primary_Addressee, 'AAA')<>ISNULL(I.Primary_Addressee, 'BBB')
        AND I.Primary_Addressee IS NOT NULL
        AND I.Primary_Addressee<>I.Primary_Org_Name
      )
      OR (
        I.Primary_Key_Indicator='O'
        AND W4.Primary_Addressee IS NULL
        AND I.Primary_Addressee=I.Primary_Org_Name
        AND (
          I.Contact_Primary_Addressee IS NOT NULL
          OR I.Contact_Last_Name IS NOT NULL
        )
      )
 
      -- Check for Primary_Org_Name filled out for Primary_Key_Indicator = 'O' (IGNORE for the following clients DC, LHSF, SMHF, UHN & LPC)
      SELECT 'Primary_Org_Name is blank for Primary_Key_Indicator = O' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Org_Name IS NULL AND Primary_Key_Indicator = 'O'
 
      -- Check for Organizations if Salutation or VariableContent1 is part of the string
      SELECT 'Salutation/Varcont1 is Org' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE Primary_Org_Name LIKE '%'+Primary_Salutation+'%' OR Primary_Org_Name LIKE '%'+VariableContent1+'%'
 
    END
 
    /* VARCONT1 QC */
    BEGIN
      -- Check invalid VariableContent1
      SELECT 'Check invalid VariableContent1' AS Issue,SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, /* VariableContent2, */ CleansingStatus
      FROM #tmpNetRecords
      WHERE isnull(VariableContent1,'') <> isnull(Primary_Salutation,'')
      and VariableContent1 is not null and Primary_Salutation in ('Friend', 'Friends', 'Friend of Nature', 'Friends of Nature','Neighbour', 'Valued Supporter', 'Supporter', 'Supporters')
 
      -- Check generic VariableContent1
      SELECT 'Check generic VariableContent1' AS Issue,SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, CleansingStatus
      FROM #tmpNetRecords
      WHERE VariableContent1 LIKE '%Friend%' OR VariableContent1 LIKE '%Neighbour%' OR VariableContent1 LIKE 'Supporter%'
 
      -- Check VariableContent1 is null when salutation is not generic
      SELECT 'VariableContent1 is null when salutation is not generic' AS Issue,SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, CleansingStatus
      FROM #tmpNetRecords 
      WHERE VariableContent1 Is Null AND Primary_Salutation Not In ('Friends of the Trail','Friend of the Trail','Cher(Chère) Ami(e)','Society Supporter', 'Friends of Nature', 'Friend of Nature', 'Supporter', 'Supporters', 'Friend', 'Friends', 'Neighbour', 'Neighbours', 'Cher ami','Chers Amis', 'Bonjour', 'Monsieur', 'Madame', 'Chère donatrice', 'Valued Supporter')
 
      -- Check VariableContent1 mismatch with Salutation
      SELECT 'VariableContent1 <> Salutation' AS Issue,SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, CleansingStatus
      FROM #tmpNetRecords 
      WHERE VariableContent1 <> Primary_Salutation OR VariableContent1 NOT LIKE Primary_Salutation
 
    END
 
    /* FRENCH SPECIFIC QC */
    BEGIN
      -- French records contain "and" or "&"
      SELECT 'French records contain "and" or "&"' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE left(Preferred_Language,1) = 'F' and 
      (Primary_Addressee like '% and %' OR Primary_Salutation like '% and %' OR
      Primary_Addressee like '%&%' OR Primary_Salutation like '%&%')
      /*
      update Phase4_FinalWork.Working 
      set 
      Primary_Addressee = REPLACE(REPLACE(Primary_Addressee,' and ',' et '),' & ',' et '),
      Primary_Salutation = REPLACE(REPLACE(Primary_Salutation,' and ',' et '),' & ',' et '),
      VariableContent1 = REPLACE(REPLACE(VariableContent1,' and ',' et '),' & ',' et ')
      WHERE left(Preferred_Language,1) = 'F' and 
      (Primary_Addressee like '% and %' OR Primary_Salutation like '% and %' OR
      Primary_Addressee like '%&%' OR Primary_Salutation like '%&%')
      */
 
      -- French records  = friend/s
      SELECT 'French records  = friend/s' AS Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation, VariableContent1, Primary_Title_1, Primary_First_Name, 
      Primary_Middle_Name, Primary_Last_Name, Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name, CleansingStatus
      FROM #tmpNetRecords
      WHERE left(Preferred_Language,1) = 'F' and 
      Primary_Salutation like 'Friend%'
 
    END
 
  END
-- ******* SECTION 2 - Seeds and Samples ******* --
  BEGIN --BEGINS SECTION 2, ENDS 1072 
    -- Check Sample quantaties
    SELECT Docket, PackageVersion, DataPanel, COUNT(1) as Volume
    FROM [Phase4_FinalWork].[Samples]
    GROUP BY Docket, PackageVersion, DataPanel
    ORDER BY Docket, PackageVersion, DataPanel
 
    --Check that there are no duplicate SeqNumbers  in Seeds/Samples
    SELECT SeqNumber, COUNT(*) as [Qty]
    FROM [Phase4_FinalWork].[Seeds]
    GROUP BY SeqNumber
    HAVING COUNT(*) > 1
 
    SELECT SeqNumber, COUNT(*) as [Qty]
    FROM [Phase4_FinalWork].[Samples]
    GROUP BY SeqNumber
    HAVING COUNT(*) > 1
 
    -- Seeds by PackageVersion
    SELECT 
      CASE WHEN Segment = 'BlakelySeeds' THEN 'Blakely' ELSE 'Client' END AS SeedList,
      Docket,
      Primary_Addressee AS Addressee,
      Primary_Org_Name AS CompanyName,
      Preferred_Addrline1 AS AddressLine1,
      Preferred_Addrline2 AS AddressLine2,
      Preferred_City AS City,
      Preferred_ProvinceState AS Province,
      Preferred_Postal_Code AS PostalCode,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P1' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P1,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P2' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P2,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P3' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P3,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P4' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P4,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P5' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P5,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P6' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P6,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P7' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P7,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P8' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P8,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P9' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P9,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P10' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P10,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P11' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P11,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P12' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P12,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P13' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P13,
      CASE WHEN SUM(CASE WHEN PackageVersion = 'P14' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P14,

      CASE WHEN SUM(CASE WHEN PackageVersion = 'P15' THEN 1 ELSE 0 END) > 0 THEN 'X' ELSE '' END AS P15
    FROM [Phase4_FinalWork].[Seeds]
    WHERE Segment Like '%SEED%'
    GROUP BY
      CASE WHEN Segment = 'BlakelySeeds' THEN 'Blakely' ELSE 'Client' END,
      Docket,
      Primary_Addressee,
      Primary_Org_Name,
      Preferred_Addrline1,
      Preferred_Addrline2,
      Preferred_City,
      Preferred_ProvinceState,
      Preferred_Postal_Code
    ORDER BY Docket,SeedList, min(Custom1), Addressee, Preferred_Postal_Code
 
    -- Check that Seeds Custom fields match Originals
    SELECT DISTINCT 
    S.PackageVersion, S.DataPanel, 
    S.Ask1, S.Ask2, S.Ask3, 
    W.Ask1 as [W4 Ask1], W.Ask2 as [W4 Ask2], W.Ask3  as [W4 Ask3], 
    S.AppealCode, W.AppealCode  as [W4 AppealCode], 
    S.PackageCode, W.PackageCode  as [W4 PackageCode] , 
    S.SourceCode, W.SourceCode  as [W4 SourceCode] , 
    S.VariableContent3, W.VariableContent3   as [W4 VariableContent3] ,
    S.Custom1, W.Custom1 as [W4 Custom1], 
    S.Custom2, W.Custom2 as [W4 Custom2], 
    S.Custom3, W.Custom3 as [W4 Custom3], 
    S.Custom4, W.Custom4 as [W4 Custom4],
    S.Custom5, W.Custom5 as [W4 Custom5], 
    S.Custom6, W.Custom6 as [W4 Custom6],
    S.Custom7, W.Custom7 as [W4 Custom7], 
    S.Custom8, W.Custom8 as [W4 Custom8], 
    S.Custom9, W.Custom9 as [W4 Custom9], 
    S.Custom10, W.Custom10 as [W4 Custom10], 
    S.Custom11, W.Custom11 as [W4 Custom11], 
    S.Custom12, W.Custom12 as [W4 Custom12],
    S.Scanline, W.Scanline  as [W4 Scanline]
    FROM [Phase4_FinalWork].[Seeds] S
    JOIN [Phase4_FinalWork].[Working] W on S.OriginalSeqNumber = W.SeqNumber
    WHERE 
    ISNULL(S.Ask1,'') <> ISNULL(W.Ask1,'') OR ISNULL(S.Ask2,'') <> ISNULL(W.Ask2,'') OR ISNULL(S.Ask3,'') <> ISNULL(W.Ask3,'') OR 
    ISNULL(S.Custom1,'') <> ISNULL(W.Custom1,'') OR ISNULL(S.Custom2,'') <> ISNULL(W.Custom2,'') OR ISNULL(S.Custom3,'') <> ISNULL(W.Custom3,'') OR 
    ISNULL(S.Custom4,'') <> ISNULL(W.Custom4,'') OR ISNULL(S.Custom5,'') <> ISNULL(W.Custom5,'') OR ISNULL(S.Custom6,'') <> ISNULL(W.Custom6,'') OR 
    ISNULL(S.Custom7,'') <> ISNULL(W.Custom7,'') OR ISNULL(S.Custom8,'') <> ISNULL(W.Custom8,'') OR ISNULL(S.Custom9,'') <> ISNULL(W.Custom9,'') OR 
    ISNULL(S.Custom10,'') <> ISNULL(W.Custom10,'') OR ISNULL(S.Custom11,'') <> ISNULL(W.Custom11,'') OR ISNULL(S.Custom12,'') <> ISNULL(W.Custom12,'') OR
    ISNULL(S.AppealCode,'') <> ISNULL(W.AppealCode,'') OR ISNULL(S.PackageCode,'') <> ISNULL(W.PackageCode,'') OR 
    ISNULL(S.SourceCode,'') <> ISNULL(W.SourceCode,'') OR ISNULL(S.VariableContent3,'') <> ISNULL(W.VariableContent3,'')

    -- Check that Sample Custom fields match Originals
    SELECT DISTINCT 
    S.PackageVersion, S.DataPanel, 
    S.Ask1, S.Ask2, S.Ask3, 
    W.Ask1 as [W4 Ask1], W.Ask2 as [W4 Ask2], W.Ask3  as [W4 Ask3], 
    S.AppealCode, W.AppealCode  as [W4 AppealCode], 
    S.PackageCode, W.PackageCode  as [W4 PackageCode] , 
    S.SourceCode, W.SourceCode  as [W4 SourceCode] , 
    S.VariableContent3, W.VariableContent3   as [W4 VariableContent3] ,
    S.Custom1, W.Custom1 as [W4 Custom1], 
    S.Custom2, W.Custom2 as [W4 Custom2], 
    S.Custom3, W.Custom3 as [W4 Custom3], 
    S.Custom4, W.Custom4 as [W4 Custom4],
    S.Custom5, W.Custom5 as [W4 Custom5], 
    S.Custom6, W.Custom6 as [W4 Custom6],
    S.Custom7, W.Custom7 as [W4 Custom7], 
    S.Custom8, W.Custom8 as [W4 Custom8], 
    S.Custom9, W.Custom9 as [W4 Custom9], 
    S.Custom10, W.Custom10 as [W4 Custom10], 
    S.Custom11, W.Custom11 as [W4 Custom11], 
    S.Custom12, W.Custom12 as [W4 Custom12],
    S.Scanline, W.Scanline  as [W4 Scanline]
    FROM [Phase4_FinalWork].[Samples] S
    JOIN [Phase4_FinalWork].[Working] W on S.OriginalSeqNumber = W.SeqNumber
    WHERE 
    ISNULL(S.Ask1,'') <> ISNULL(W.Ask1,'') OR ISNULL(S.Ask2,'') <> ISNULL(W.Ask2,'') OR ISNULL(S.Ask3,'') <> ISNULL(W.Ask3,'') OR 
    ISNULL(S.Custom1,'') <> ISNULL(W.Custom1,'') OR ISNULL(S.Custom2,'') <> ISNULL(W.Custom2,'') OR ISNULL(S.Custom3,'') <> ISNULL(W.Custom3,'') OR 
    ISNULL(S.Custom4,'') <> ISNULL(W.Custom4,'') OR ISNULL(S.Custom5,'') <> ISNULL(W.Custom5,'') OR ISNULL(S.Custom6,'') <> ISNULL(W.Custom6,'') OR 
    ISNULL(S.Custom7,'') <> ISNULL(W.Custom7,'') OR ISNULL(S.Custom8,'') <> ISNULL(W.Custom8,'') OR ISNULL(S.Custom9,'') <> ISNULL(W.Custom9,'') OR 
    ISNULL(S.Custom10,'') <> ISNULL(W.Custom10,'') OR ISNULL(S.Custom11,'') <> ISNULL(W.Custom11,'') OR ISNULL(S.Custom12,'') <> ISNULL(W.Custom12,'') OR
    ISNULL(S.AppealCode,'') <> ISNULL(W.AppealCode,'') OR ISNULL(S.PackageCode,'') <> ISNULL(W.PackageCode,'') OR 
    ISNULL(S.SourceCode,'') <> ISNULL(W.SourceCode,'') OR ISNULL(S.VariableContent3,'') <> ISNULL(W.VariableContent3,'')
 
    -- Check Seed Custom / VariableContent to ensure no personal info ends up in seeds
    SELECT SeqNumber, 
      PackageVersion,Primary_Org_Name,
      VariableContent1, VariableContent2, VariableContent3, VariableContent4, VariableContent5, VariableContent6, VariableContent7, VariableContent8, VariableContent9, VariableContent10,
      Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12, Scanline
    FROM [Phase4_FinalWork].[Seeds]
    ORDER BY 
      PackageVersion,
      SeqNumber
 
    -- Check Samples Custom / VariableContent to ensure no personal info ends up in seeds
    SELECT SeqNumber, 
      PackageVersion,Primary_Addressee,Primary_Org_Name,
      VariableContent1, VariableContent10, VariableContent2, VariableContent3, VariableContent4, VariableContent5, VariableContent6, VariableContent7, VariableContent8, VariableContent9,
      Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12
    FROM [Phase4_FinalWork].[Samples]
    ORDER BY Docket, PackageVersion, SeqNumber
    -- Due to many issues with Seeds this query lets you visually review side by side Seeds and Original records
    ;WITH cte AS
    (SELECT 'SEED' as [RecordType], SeqNumber, Docket,
      PackageVersion,
      Primary_Addressee,VariableContent10,Primary_Salutation,VariableContent1, VariableContent2, VariableContent3, VariableContent4, VariableContent5, VariableContent6, VariableContent7, VariableContent8, VariableContent9,
      Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12, scanline,
      ROW_NUMBER() OVER (PARTITION BY Docket+PackageVersion ORDER BY Docket+PackageVersion DESC) AS rn
       FROM [Phase4_FinalWork].[Seeds]
    ) SELECT * FROM cte WHERE rn = 1
    UNION ALL
    SELECT 'DONOR' as [RecordType],SeqNumber,Docket,
      PackageVersion,
      Primary_Addressee,VariableContent10,Primary_Salutation,VariableContent1, VariableContent2, VariableContent3, VariableContent4, VariableContent5, VariableContent6, VariableContent7, VariableContent8, VariableContent9, 
      Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12, scanline, 1 as rn FROM Phase4_FinalWork.Working
    WHERE SeqNumber IN (
    SELECT OriginalSeqNumber FROM
    (SELECT OriginalSeqNumber, PackageVersion, ROW_NUMBER() OVER (PARTITION BY Docket+PackageVersion ORDER BY Docket+PackageVersion DESC) AS rn FROM [Phase4_FinalWork].[Seeds]) A
    WHERE A.rn = 1)
    ORDER BY Docket, PackageVersion,RecordType
 
    -- Due to many issues with Samples this query lets you visually review side by side Samples and Original records
    ;WITH cte AS
    (SELECT 'SAMPLE' as [RecordType], SeqNumber, Docket,
      PackageVersion,
      Primary_Addressee,VariableContent10,Primary_Salutation,VariableContent1, VariableContent2, VariableContent3, VariableContent4, VariableContent5, VariableContent6, VariableContent7, VariableContent8, VariableContent9,
      Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12, scanline,
      ROW_NUMBER() OVER (PARTITION BY Docket+PackageVersion ORDER BY Docket+PackageVersion DESC) AS rn
       FROM [Phase4_FinalWork].[Samples]
    ) SELECT * FROM cte WHERE rn = 1
    UNION ALL
    SELECT 'DONOR' as [RecordType],SeqNumber,Docket,
      PackageVersion,
      Primary_Addressee,VariableContent10,Primary_Salutation,VariableContent1, VariableContent2, VariableContent3, VariableContent4, VariableContent5, VariableContent6, VariableContent7, VariableContent8, VariableContent9, 
      Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12, scanline, 1 as rn FROM Phase4_FinalWork.Working
    WHERE SeqNumber IN (
    SELECT OriginalSeqNumber FROM
    (SELECT OriginalSeqNumber, PackageVersion, ROW_NUMBER() OVER (PARTITION BY Docket+PackageVersion ORDER BY Docket+PackageVersion DESC) AS rn FROM [Phase4_FinalWork].[Seeds]) A
    WHERE A.rn = 1)
    ORDER BY Docket, PackageVersion,RecordType
 
    -- Check that we are only sending out 1 seed per PackageVersion (unless stated on the PMX)
    SELECT Docket, Primary_Addressee, Primary_Salutation, PackageVersion, COUNT(*) as [Qty]
    FROM [Phase4_FinalWork].[Seeds]
    GROUP BY Docket, Primary_Addressee, Primary_Salutation, PackageVersion
    HAVING COUNT(*)>1
    ORDER BY Docket, Primary_Addressee, Primary_Salutation, PackageVersion
 
    --check varcont2/custom2 if First names are built
    SELECT VariableContent2, Primary_Addressee
    FROM [Phase4_FinalWork].Samples
 
    -- Check Addressee per docket - WATCH FOR MULTI DOCKET JOBS!
    SELECT DISTINCT Docket, isnull(PackageVersion, '') + isnull(DataPanel, '') as [Split], Primary_Addressee
    FROM Phase4_FinalWork.Samples
    ORDER BY Docket, isnull(PackageVersion, '') + isnull(DataPanel, ''), Primary_Addressee
 
    --check varcont2/custom2   if First names are built
    SELECT VariableContent2, Primary_Addressee
    FROM [Phase4_FinalWork].[Seeds]
 
  END
-- ******* SECTION 3 - Address ******* --
  BEGIN --BEGINS SECTION 3, ENDS 1616 
    -- Ensure Address Correction / DNM / NCOA was run
    SELECT 'tmpCorrectedData', COUNT(1) as Qty FROM [Phase2_AddressCorrection].tmpCorrectedData
    SELECT 'tmpDNM_Data', COUNT(1) as Qty FROM [Phase2_AddressCorrection].tmpDNM_Data
    SELECT 'tmpNCOA_Data', COUNT(1) as Qty FROM [Phase2_AddressCorrection].tmpNCOA_Data
 
    -- C/O in capitals
    SELECT 'C/O is all capital letters' as Issue, SeqNumber, Primary_ID, Primary_Key_Indicator, VariableContent10, VariableContent9, Primary_Org_Name 
    FROM #tmpNetRecords WHERE 
    (VariableContent10 like '%C/O%' AND VariableContent10 not like '%c/o%' collate latin1_general_bin) OR
    (VariableContent9 like '%C/O%' AND VariableContent9 not like '%c/o%' collate latin1_general_bin) OR
    (Primary_Org_Name like '%C/O%' AND Primary_Org_Name not like '%c/o%' collate latin1_general_bin) OR
    (Preferred_Addrline1 like '%C/O%' AND Preferred_Addrline1 not like '%c/o%' collate latin1_general_bin) 

    -- Lower Case C/O -> c/o
    /*
      UPDATE #P4W SET
      VariableContent10 = REPLACE(VariableContent10,'C/O','c/o'),
      VariableContent9 = REPLACE(VariableContent9,'C/O','c/o'),
      Primary_Org_Name = REPLACE(Primary_Org_Name,'C/O','c/o'),
      Preferred_Addrline1 = REPLACE(Preferred_Addrline1,'C/O','c/o')
      WHERE 
      (VariableContent10 like '%C/O%' AND VariableContent10 not like '%c/o%' collate latin1_general_bin) OR
      (VariableContent9 like '%C/O%' AND VariableContent9 not like '%c/o%' collate latin1_general_bin) OR
      (Primary_Org_Name like '%C/O%' AND Primary_Org_Name not like '%c/o%' collate latin1_general_bin) OR
      (Preferred_Addrline1 like '%C/O%' AND Preferred_Addrline1 not like '%c/o%' collate latin1_general_bin) 
    */
 
    -- PO box incorrectly capitalized in Address fields
    SELECT 'PO box incorrectly capitalized' as Issue, SeqNumber, Primary_ID, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3 FROM #tmpNetRecords WHERE 
    ((Preferred_Addrline1 like 'PO %' or Preferred_Addrline1 like '% PO %' or Preferred_Addrline1 like '% PO' or Preferred_Addrline1 like '%PO[0-9]%') AND Preferred_Addrline1 not like '%PO%' collate latin1_general_bin)
    or 
    ((Preferred_Addrline2 like 'PO %' or Preferred_Addrline2 like '% PO %' or Preferred_Addrline2 like '% PO' or Preferred_Addrline2 like '%PO[0-9]%') AND Preferred_Addrline2 not like '%PO%' collate latin1_general_bin)
 
    -- RR incorrectly capitalized in Address fields
    SELECT 'RR incorrectly capitalized' as Issue, SeqNumber, Primary_ID, Preferred_Addrline1, REPLACE(Preferred_Addrline1,'Rr','RR') COLLATE LATIN1_GENERAL_bin  AS  Corrected_Addrline1, 
    Preferred_Addrline2, REPLACE(Preferred_Addrline2,'Rr','RR') COLLATE LATIN1_GENERAL_bin  AS  Preferred_Addrline2,
    Preferred_Addrline3, REPLACE(Preferred_Addrline3,'Rr','RR') COLLATE LATIN1_GENERAL_bin  AS  Preferred_Addrline3
    FROM #tmpNetRecords WHERE 
    ((Preferred_Addrline1 like 'RR %' or Preferred_Addrline1 like '% RR %' or Preferred_Addrline1 like '% RR' or Preferred_Addrline1 like '%RR[0-9#.]%') AND Preferred_Addrline1 not like '%RR%' collate latin1_general_bin)
    or 
    ((Preferred_Addrline2 like 'RR %' or Preferred_Addrline2 like '% RR %' or Preferred_Addrline2 like '% RR' or Preferred_Addrline2 like '%RR[0-9#.]%') AND Preferred_Addrline2 not like '%RR%' collate latin1_general_bin)

    /*
    UPDATE P4W SET Preferred_Addrline1 = REPLACE(Preferred_Addrline1,'Rr','RR') COLLATE LATIN1_GENERAL_bin 
    WHERE ((Preferred_Addrline1 like 'RR %' or Preferred_Addrline1 like '% RR %' or Preferred_Addrline1 like '% RR' or Preferred_Addrline1 like '%RR[0-9#.]%') AND Preferred_Addrline1 not like '%RR%' collate latin1_general_bin)
    UPDATE P4W SET Preferred_Addrline2 = REPLACE(Preferred_Addrline2,'Rr','RR') COLLATE LATIN1_GENERAL_bin
    WHERE ((Preferred_Addrline2 like 'RR %' or Preferred_Addrline2 like '% RR %' or Preferred_Addrline2 like '% RR' or Preferred_Addrline2 like '%RR[0-9#.]%') AND Preferred_Addrline2 not like '%RR%' collate latin1_general_bin)
    */
 
    -- Check for leading/trailing invalid charaters in Address
    SELECT 'leading/trailing invalid charaters in Address' as Issue, SeqNumber,Primary_ID, Preferred_Addrline1, Preferred_Addrline2, Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code
    FROM #tmpNetRecords 
    WHERE 
    LTRIM(RTRIM(LEFT(Preferred_Addrline1, 1))) like '[''X!@#$^*|\}{";:/?><,+=_~`0-]'
    OR LTRIM(RTRIM(LEFT(Preferred_Addrline2, 1))) like '[''X!@#$^*|\}{";:/?><,+=_~`0-]'
    OR LTRIM(RTRIM(right(Preferred_Addrline1, 1))) like '[''!@#$^*|\}{";:/?><,+=_~`-]'
    OR LTRIM(RTRIM(right(Preferred_Addrline2, 1))) like '[''!@#$^*|\}{";:/?><,+=_~`-]'
 
    --remove unwanted characters at begining of addressline
    /*
      update Phase4_FinalWork.Working
      set Preferred_Addrline1 = LTRIM(RTRIM(RIGHT(Preferred_Addrline1,len(Preferred_Addrline1)-1)))
      WHERE LTRIM(RTRIM(LEFT(Preferred_Addrline1, 1)))like '[''!@#$^*|\}{";:/?><,+=_~`0-]'
 
      update Phase4_FinalWork.Working
      set Preferred_Addrline1 = LTRIM(RTRIM(LEFT(Preferred_Addrline1,len(Preferred_Addrline1)-1)))
      WHERE LTRIM(RTRIM(RIGHT(Preferred_Addrline1, 1)))like '[''!@#$^*|\}{";:/?><,+=_~`-]'
 
      update Phase4_FinalWork.Working
      set Preferred_Addrline2 = LTRIM(RTRIM(RIGHT(Preferred_Addrline2,len(Preferred_Addrline2)-1)))
      WHERE LTRIM(RTRIM(LEFT(Preferred_Addrline2, 1)))like '[''!@#$^*|\}{";:/?><,+=_~`0-]'
 
      update Phase4_FinalWork.Working
      set Preferred_Addrline2 = LTRIM(RTRIM(LEFT(Preferred_Addrline2,len(Preferred_Addrline2)-1)))
      WHERE LTRIM(RTRIM(RIGHT(Preferred_Addrline2, 1)))like '[''!@#$^*|\}{";:/?><,+=_~`-]'
    */
 
    -- Ensure Address Correction was applied (Either FROM AC or NCOA)
    SELECT 'Ensure AC (Either FROM AC or NCOA) was applied' as Issue, W4.SeqNumber, W4.Primary_ID,NC.NCOA, 
    W4.Primary_Addressee, W4.VariableContent10, W4.Primary_Org_Name, W4.VariableContent9, 
    W4.[Preferred_AddrLine1], W4.[Preferred_AddrLine2], W4.[Preferred_Addrline3],
    W4.[Preferred_City], W4.[Preferred_ProvinceState], W4.[Preferred_Postal_Code], W4.[Preferred_Country], W4.AddrCorrectionStatus,
    ISNULL(NC.[ADD], ISNULL(AC.[ADD], NULL)) AS [ADD], 
    ISNULL(NC.[ADD2], ISNULL(AC.[ADD2], NULL)) AS [ADD2], 
    ISNULL(NC.[CITY], ISNULL(AC.[CITY], NULL)) AS [CITY],
    ISNULL(NC.[PROV], ISNULL(AC.[PROV], NULL)) AS [PROV], 
    ISNULL(NC.[PC], ISNULL(AC.[PC], NULL)) AS [PC], 
    ISNULL(NC.[COUNTRY], ISNULL(AC.[COUNTRY], NULL)) AS [COUNTRY],  
    W1.Preferred_Country AS Incoming_Country
    FROM #tmpNetRecords W4 
    LEFT JOIN [Phase2_AddressCorrection].tmpCorrectedData AC on W4.SeqNumber = AC.SeqNumber
    LEFT JOIN [Phase2_AddressCorrection].tmpNCOA_Data NC on W4.SeqNumber = NC.SeqNumber
    LEFT JOIN [Phase1_Cleansing].Working W1 ON W4.SeqNumber = W1.SeqNumber
    WHERE ISNULL(NC.NCOA, '') NOT IN ('AB', 'ABC', 'AF', 'AFC', 'AI', 'AIC')
    AND (
      ISNULL(W4.[Preferred_AddrLine1], '') <> ISNULL(NC.[ADD], ISNULL(AC.[ADD], '')) OR
      ISNULL(W4.[Preferred_AddrLine2], '') <> ISNULL(NC.[ADD2], ISNULL(AC.[ADD2], '')) OR
      ISNULL(W4.[Preferred_City], '') <> ISNULL(NC.[CITY], ISNULL(AC.[CITY], '')) OR
      ISNULL(W4.[Preferred_ProvinceState], '') <> ISNULL(NC.[PROV], ISNULL(AC.[PROV], '')) OR
      ISNULL(W4.[Preferred_Postal_Code], '') <> ISNULL(NC.[PC], ISNULL(AC.[PC], '')) 
    )
 
    -- Ensure DNM Records were removed
    SELECT 'Do Not Mail records in the data' as Issue, * 
    FROM [Phase4_FinalWork].Working W4 
    JOIN [Phase2_AddressCorrection].tmpDNM_Data C on W4.SeqNumber = C.SeqNumber
    WHERE DNM_CODES = 'UC' And Substring(W4.SeqNumber, 7, 1) <> 'M'
 
    -- Ensure NCOA was applied
    SELECT 'Check NCOA was applied' as Issue, W4.SeqNumber, C.NCOA, Primary_ID,
    Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9, Primary_Salutation,
    VariableContent1, VariableContent2,
    --Primary_Title_1, Primary_First_Name, Primary_Middle_Name, Primary_Last_Name,
    --Spouse_Title_1, Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name
    VariableContent6, VariableContent7,
    Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, 
    Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code, Preferred_Country,
    C.*
    FROM #tmpNetRecords W4 join
      [Phase2_AddressCorrection].tmpNCOA_Data C on W4.SeqNumber = C.SeqNumber
    WHERE C.NCOA IN ('AB', 'ABC', 'AF', 'AFC', 'AI', 'AIC')
    AND (
      ISNULL(W4.[Preferred_AddrLine1], '') <> ISNULL(C.[ADD], '') OR
      ISNULL(W4.[Preferred_AddrLine2], '') <> ISNULL(C.[ADD2], '') OR
      ISNULL(W4.[Preferred_City], '') <> ISNULL(C.[CITY], '') OR
      ISNULL(W4.[Preferred_ProvinceState], '') <> ISNULL(C.[PROV], '') OR
      ISNULL(W4.[Preferred_Postal_Code], '') <> ISNULL(C.[PC], '') 
    )
 
    -- Address Fields contain "ADDRESS"
    SELECT 'Address fields contain "Address"' as Issue, SeqNumber, Primary_ID, AddrCorrectionStatus, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3
    FROM #tmpNetRecords
    WHERE Preferred_Addrline1 like '%ADDRESS%' OR Preferred_Addrline2 like '%ADDRESS%' OR Preferred_Addrline3 like '%ADDRESS%'
 
    -- Unknown / NA N/A / Anonymous / Not shared by donor in address fields
    SELECT 'Unknown/NA/Anonymous in address fields' as Issue, SeqNumber, Primary_ID, Preferred_Addrline1, Preferred_Addrline2
    FROM #tmpNetRecords
    WHERE 
    Preferred_Addrline1 like '%Unknown%' or Preferred_Addrline2 like '%Unknown%'
    or Preferred_Addrline1 like '%N/A%' or Preferred_Addrline2 like '%N/A%'
    or Preferred_Addrline1 = '-' or Preferred_Addrline2 = '-'
    or Preferred_Addrline1 = 'NA' or Preferred_Addrline2 = 'NA-'
    or Preferred_Addrline1 LIKE '%Not Shared By Donor%' or Preferred_Addrline2 LIKE '%Not Shared By Donor%'
 
    -- Province Postal Don't Match
    SELECT 'Province Postal Dont Match' as Issue, SeqNumber, Primary_ID, Priority, Segment, PackageVersion, DataPanel, Preferred_Addrline1, Preferred_Addrline2,Preferred_ProvinceState, Preferred_Postal_Code,Preferred_Country FROM Phase4_FinalWork.Working 
    WHERE SeqNumber NOT IN
    (SELECT SeqNumber FROM Phase4_FinalWork.Working W INNER JOIN [_Master_].[dbo].[tblProvinces] P ON REPLACE(Preferred_ProvinceState,'(Québec)','QC') = ProvinceShort AND LEFT(W.Preferred_Postal_Code,1) = P.FirstCharacter)
    AND ((Preferred_Country = 'Canada' OR Preferred_Country = 'CAN') OR Preferred_Country IS NULL) AND Preferred_ProvinceState IS NOT NULL AND Preferred_Postal_Code IS NOT NULL 
    ORDER BY Preferred_ProvinceState
 
    --check for any repeating words in selected field --Preferred_addrline1
    SELECT 'Repeating - Addrline1' as Issue, SeqNumber, Primary_ID, Preferred_addrline1,Preferred_Addrline2,Preferred_Addrline3,Preferred_Addrline4,Preferred_Addrline5,Preferred_City,Preferred_ProvinceState,Preferred_Postal_Code,Preferred_Country FROM #tmpNetRecords WHERE SeqNumber in (
    SELECT w.SeqNumber FROM Phase4_FinalWork.Working w
    CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(W.Preferred_addrline1,'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),'  ',' '),' ')--selected field
    WHERE value not like 'St'
    GROUP BY VALUE,w.SeqNumber
    HAVING COUNT(w.SeqNumber) >1
    ) ORDER BY SeqNumber
 
    --check for any repeating words in selected field --Preferred_addrline2
    SELECT 'Repeating - Addrline2' as Issue, SeqNumber, Primary_ID, Preferred_addrline1,Preferred_Addrline2,Preferred_Addrline3,Preferred_Addrline4,Preferred_Addrline5,Preferred_City,Preferred_ProvinceState,Preferred_Postal_Code,Preferred_Country FROM #tmpNetRecords WHERE SeqNumber in (
    SELECT w.SeqNumber FROM #tmpNetRecords w
    CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(W.Preferred_addrline2,'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),'  ',' '),' ')--selected field
    GROUP BY VALUE,w.SeqNumber
    HAVING COUNT(w.SeqNumber) >1
    ) ORDER BY SeqNumber
 
    --check for any repeating words in selected field --Preferred_addrline1+Preferred_addrline2
    SELECT 'Repeating - Addrline1+2' as Issue, SeqNumber, Primary_ID, Preferred_addrline1,Preferred_Addrline2,Preferred_Addrline3,Preferred_Addrline4,Preferred_Addrline5,Preferred_City,Preferred_ProvinceState,Preferred_Postal_Code,Preferred_Country FROM #tmpNetRecords WHERE SeqNumber in (
    SELECT w.SeqNumber FROM Phase4_FinalWork.Working w
    CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(W.Preferred_addrline1+' '+W.Preferred_Addrline2,'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),'  ',' '),' ')--selected field
    GROUP BY VALUE,w.SeqNumber
    HAVING COUNT(w.SeqNumber) >1
    ) ORDER BY SeqNumber
 
    --check for any non-vowel non Capital Case words in Addrline1
    SELECT 'non-vowel non Capital Case words in Addrline1' as Issue, SeqNumber, Primary_ID, 'Non-vowel'  as Issue, Preferred_addrline1 
    FROM #tmpNetRecords 
    WHERE SeqNumber in (
      SELECT w.SeqNumber FROM #tmpNetRecords w
      CROSS APPLY string_split(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(trim(W.Preferred_addrline1),'.',' ') ,',',' '),'-',' '),'/',' '),'(',' '),')',' '),'  ',' '),'  ',' '),' ')--selected field
      WHERE 
      [value] NOT like '%[aeéioyu0-9]%' -- For addressee with dual names
      --AND value not like UPPER(value) collate latin1_general_bin
      --and value not like '%[0-9]%'
      and len([value])>2
      and [value] not in ('Crt','Ctr','Csc','Cyr','Gdns','Hwy','Blvd','Pvt','Stn','Lcd','Pky','Hts','Pkwy','Twp','Str','Trl','LPH','Flr','bldg','Mtn','Drwy','Vlg','Bsmt','Cdn','Twln','Twn')  
    ) ORDER BY len(Preferred_addrline1)
 
    -- Penthouses & Townhouses casing
    SELECT 'Penthouses & Townhouses casing' as Issue, SeqNumber, Primary_ID, Preferred_Addrline1  
    FROM #tmpNetRecords
    WHERE (Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Ph[0-9]%' OR Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Ph [0-9]%' OR
      Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Uph[0-9]%' OR Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Uph [0-9]%' OR
      Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Lph[0-9]%' OR Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Lph [0-9]%' OR
      Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Sph[0-9]%' OR Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Sph [0-9]%' OR
      Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Th[0-9]%' OR Preferred_Addrline1 COLLATE Latin1_General_CS_AS like '%Th [0-9]%') AND Preferred_Addrline1 COLLATE Latin1_General_CS_AS not like '%[0-4]th%'
 
    -- French casing incorrect for short - CHECK AGAINST PHASE1 - Original address
    SELECT 'French casing incorrect for short' as Issue, 
    W4.SeqNumber, W4.Preferred_Addrline1 as [W4 Preferred_Addrline1],
    W4.Preferred_Addrline2 as [W4Preferred_Addrline2],
    W4.Preferred_City as [W4 Preferred_City],
    W1.Preferred_Addrline1,
    W1.Preferred_Addrline2,
    W1.Preferred_City
    FROM #tmpNetRecords AS W4
    INNER JOIN Phase1_Cleansing.Working AS W1 ON W4.SeqNumber=W1.SeqNumber
    WHERE (
      (W4.Preferred_City LIKE '% A %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% a %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% À %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% à %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Au %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% au %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Aux %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% aux %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% De %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% de %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Des %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% des %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Du %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% du %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% D''%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% d''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Le %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% le %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% La %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% la %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Les %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% les %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% L''%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% l''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Sous %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% sous %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '% Sur %' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '% sur %' COLLATE Latin1_General_BIN)
      -- dashes
      OR (W4.Preferred_City LIKE '%-A-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-a-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-À-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-à-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Au-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-au-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Aux-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-aux-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-De-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-de-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Des-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-des-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Du-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-du-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-D''%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-d''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Le-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-le-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-La-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-la-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Les-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-les-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-L''%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-l''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Sous-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-sous-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_City LIKE '%-Sur-%' COLLATE Latin1_General_BIN AND W1.Preferred_City LIKE '%-sur-%' COLLATE Latin1_General_BIN)
      -- Preferred_Addrline1
      OR (W4.Preferred_Addrline1 LIKE '% A %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% a %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% À %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% à %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Au %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% au %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Aux %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% aux %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% De %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% de %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Des %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% des %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Du %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% du %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% D''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% d''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Le %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% le %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% La %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% la %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Les %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% les %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% L''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% l''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Sous %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% sous %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '% Sur %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% sur %' COLLATE Latin1_General_BIN)
      -- dashes
      OR (W4.Preferred_Addrline1 LIKE '%-A-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-a-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-À-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-à-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-À-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '% à %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Au-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-au-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Aux-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-aux-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-De-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-de-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Des-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-des-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Du-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-du-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-D''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-d''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Le-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-le-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-La-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-la-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Les-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-les-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-L''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-l''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Sous-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-sous-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline1 LIKE '%-Sur-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline1 LIKE '%-sur-%' COLLATE Latin1_General_BIN)
      -- Preferred_Addrline2
      OR (W4.Preferred_Addrline2 LIKE '% A %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% a %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% À %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% à %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Au %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% au %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Aux %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% aux %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% De %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% de %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Des %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% des %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Du %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% du %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% D''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% d''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Le %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% le %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% La %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% la %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Les %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% les %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% L''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% l''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Sous %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% sous %' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '% Sur %' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '% sur %' COLLATE Latin1_General_BIN)
      -- dashes
      OR (W4.Preferred_Addrline2 LIKE '%-A-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-a-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-À-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-à-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Au-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-au-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Aux-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-aux-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-De-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-de-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Des-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-des-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Du-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-du-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-D''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-d''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Le-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-le-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-La-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-la-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Les-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-les-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-L''%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-l''%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Sous-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-sous-%' COLLATE Latin1_General_BIN)
      OR (W4.Preferred_Addrline2 LIKE '%-Sur-%' COLLATE Latin1_General_BIN AND W1.Preferred_Addrline2 LIKE '%-sur-%' COLLATE Latin1_General_BIN)
    )
    --Check for random characters in Address
    SELECT 'Random characters in Address' as Issue, SeqNumber, Primary_ID, Preferred_Addrline1, Preferred_Addrline2, Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code
    FROM #tmpNetRecords 
    WHERE Preferred_Addrline1 like '%[!@$^*|\}{";:?><+=_~)(]%'
    Or Preferred_Addrline2 like '%[!@$^*|\}{";:?><+=_~)(]%'
    Or Preferred_Addrline3 like '%[!@$^*|\}{";:?><+=_~)(]%'
    Or Preferred_Addrline4 like '%[!@$^*|\}{";:?><+=_~)(]%'
    Or Preferred_Addrline5 like '%[!@$^*|\}{";:?><+=_~)(]%'
    Or Preferred_City like '%[!@$^*|\}{";:/?><+=_~)(]%'
    Or Preferred_Postal_Code like '%[!@$^*|\}{";:/?><+=_~)(]%'
 
    --Addr1 contained in Addr2 or vice-versa
    SELECT 'Addr1 contained in Addr2 or vice-versa' as Issue, SeqNumber, Primary_ID, Preferred_Addrline1, Preferred_Addrline2, Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code
    FROM #tmpNetRecords 
    WHERE 
    (
    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Preferred_Addrline1,' ',''),'-',''),'/',''),'.',''),',',''),' ','')
    like '%'+nullif(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Preferred_Addrline2,' ',''),'-',''),'/',''),'.',''),',',''),' ',''),'')+'%')
    OR
    (
    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Preferred_Addrline2,' ',''),'-',''),'/',''),'.',''),',',''),' ','')
    like '%'+nullif(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Preferred_Addrline1,' ',''),'-',''),'/',''),'.',''),',',''),' ',''),'')+'%')
 
    -- Check for duplicated info mixed within address fields i.e. c/o (move to primary_org_name/varcont10/9 accordingly)
    SELECT 'Duplicated info within address fields' as Issue, SeqNumber, Primary_ID, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9,
    Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5
    FROM #tmpNetRecords
    WHERE Variablecontent10 = Preferred_Addrline1 
    OR Variablecontent9 = Preferred_Addrline1
    OR VariableContent9 = VariableContent10
    OR Preferred_Addrline1 LIKE '%' + Primary_Org_Name + '%' OR Preferred_Addrline1 LIKE '%' + Primary_Addressee + '%' OR Preferred_Addrline1 LIKE '%' + VariableContent10 + '%' OR Preferred_Addrline1 LIKE '%' + VariableContent9 + '%'
    OR Preferred_Addrline2 LIKE '%' + Primary_Org_Name + '%' OR Preferred_Addrline2 LIKE '%' + Primary_Addressee + '%' OR Preferred_Addrline2 LIKE '%' + VariableContent10 + '%' OR Preferred_Addrline2 LIKE '%' + VariableContent9 + '%'
    OR Preferred_Addrline3 LIKE '%' + Primary_Org_Name + '%' OR Preferred_Addrline3 LIKE '%' + Primary_Addressee + '%' OR Preferred_Addrline3 LIKE '%' + VariableContent10 + '%' OR Preferred_Addrline3 LIKE '%' + VariableContent9 + '%'
    OR Preferred_Addrline4 LIKE '%' + Primary_Org_Name + '%' OR Preferred_Addrline4 LIKE '%' + Primary_Addressee + '%' OR Preferred_Addrline4 LIKE '%' + VariableContent10 + '%' OR Preferred_Addrline4 LIKE '%' + VariableContent9 + '%'
    OR Preferred_Addrline5 LIKE '%' + Primary_Org_Name + '%' OR Preferred_Addrline5 LIKE '%' + Primary_Addressee + '%' OR Preferred_Addrline5 LIKE '%' + VariableContent10 + '%' OR Preferred_Addrline5 LIKE '%' + VariableContent9 + '%'
 
    -- Check for all duplicated C/O's in all address fields
    SELECT 'Duplicated C/Os in all address fields' as Issue, SeqNumber, Primary_ID, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9,
      Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5
    FROM #tmpNetRecords
    WHERE (
      (Preferred_Addrline1 like '%C/O%' or Preferred_Addrline2 like '%C/O%')
      AND (
        Primary_Addressee like '%C/O%' or
        Primary_Salutation like '%C/O%' or
        VariableContent1 like '%C/O%' or
        VariableContent2 like '%C/O%' or
        Primary_Org_Name like '%C/O%' or
        VariableContent10 like '%C/O%' or
        VariableContent9 like '%C/O%'
      )
    )
    OR (ISNULL(Primary_Org_Name, '') LIKE '%' + REPLACE(REPLACE(REPLACE(VariableContent9, 'c/o', ''), '.', ''), ',', '') + '%' AND Primary_Org_Name IS NOT NULL AND VariableContent9 IS NOT NULL)
    OR (ISNULL(VariableContent9, '') LIKE '%' + REPLACE(REPLACE(REPLACE(Primary_Org_Name, 'c/o', ''), '.', ''), ',', '') + '%' AND Primary_Org_Name IS NOT NULL AND VariableContent9 IS NOT NULL)
    OR (ISNULL(VariableContent10, '') LIKE '%' + REPLACE(REPLACE(REPLACE(Primary_Org_Name, 'c/o', ''), '.', ''), ',', '') + '%' AND VariableContent10 IS NOT NULL AND Primary_Org_Name IS NOT NULL)
    OR (ISNULL(VariableContent10, '') LIKE '%' + REPLACE(REPLACE(REPLACE(VariableContent9, 'c/o', ''), '.', ''), ',', '') + '%' AND VariableContent10 IS NOT NULL AND VariableContent9 IS NOT NULL)
 
    -- Check for proper cascade of name/org fields on NAB (Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9)
    SELECT 'Improper cascade of name/org fields on NAB' as Issue, SeqNumber, Primary_ID, Primary_Key_Indicator, Primary_Addressee, VariableContent10, Primary_Org_Name, VariableContent9,
    Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5
    FROM #tmpNetRecords
    WHERE (LEN(ISNULL(Primary_Addressee, ''))=0 AND (LEN(ISNULL(VariableContent10, ''))>0 OR (LEN(ISNULL(VariableContent9, ''))>0 AND LEN(ISNULL(Primary_Org_Name, ''))=0)))
    OR (LEN(ISNULL(Primary_Org_Name, ''))=0 AND LEN(ISNULL(VariableContent9, ''))>0)
    OR (Primary_Addressee LIKE '%c/o%' OR Primary_Addressee LIKE '%o/a%' OR Primary_Addressee LIKE '%a/s%')

    -- Check all Canadian records with invalid postal codes
    SELECT 'Canadian records with invalid postal codes' as Issue, SeqNumber, Primary_ID, Priority, Segment, PackageVersion,
    Primary_Addressee, Primary_Salutation,
    Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5, Preferred_City, Preferred_ProvinceState, Preferred_Country, Preferred_Postal_Code,
    AddrCorrectionStatus
    FROM #tmpNetRecords
    WHERE isnull(Preferred_Postal_Code,'') NOT LIKE '[A-Z][0-9][A-Z] [0-9][A-Z][0-9]' COLLATE LATIN1_GENERAL_BIN and isnull(Preferred_Country,'') like ''
 
    -- Check all records without postal code or address
    SELECT 'Records without postal code or address' as Issue, SeqNumber, Primary_ID, Priority, Segment, PackageVersion, Primary_ID,Primary_Org_Name,
    Primary_Addressee, Primary_Salutation,
    Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5, Preferred_City, Preferred_ProvinceState, Preferred_Country, Preferred_Postal_Code,
    AddrCorrectionStatus
    FROM #tmpNetRecords
    WHERE REPLACE(isnull(Preferred_Postal_Code,''), '.', '') = '' 
    or REPLACE(isnull(Preferred_Addrline1,''), '.', '') = ''
    or REPLACE(isnull(Preferred_City, ''), '.', '') = ''
 
    --'Attn' in incoming address being moved after Address Correction (Check for OFB Specifically)
    SELECT 'Attn in incoming address being moved' as Issue, W.SeqNumber, W.Primary_ID, W.Primary_Addressee, W.VariableContent10, W.Primary_Org_Name, W.VariableContent9, W.Preferred_Addrline1, W.Preferred_Addrline2, 
    I.Preferred_Addrline1 AS Incoming_Addr1, I.Preferred_Addrline2 AS Incoming_Addr2
    FROM #tmpNetRecords AS W
    INNER JOIN Input.GrossMailingRecords AS I ON W.SeqNumber=I.SeqNumber
    WHERE LEFT(I.Preferred_Addrline1,4)='Attn' AND LEFT(W.Preferred_Addrline1,4)<>'Attn'
 
    -- Missing Address Fields
    SELECT 'Missing address fields' as Issue, SeqNumber, Primary_ID, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_City, Preferred_Postal_Code, Preferred_ProvinceState, Preferred_Country
    FROM #tmpNetRecords
    WHERE 
    (Preferred_Country = 'Canada' OR Preferred_Country IS NULL)
    AND
    (((Preferred_Addrline1 IS NULL OR Preferred_Addrline1 = '')
    AND (Preferred_City IS NULL OR Preferred_City = ''))
    OR
    ((Preferred_City IS NULL OR Preferred_City = '')
    AND (Preferred_Postal_Code IS NULL OR Preferred_Postal_Code = ''))
    OR
    ((Preferred_Addrline1 IS NULL OR Preferred_Addrline1 = '')
    AND (Preferred_Postal_Code IS NULL OR Preferred_Postal_Code = ''))
 
    OR
    ((Preferred_City IS NULL OR Preferred_City = '')
    ))
 
    -- US/Foreign records missing country after running address correction
    SELECT 'US/Foreign records missing country after running address correction' as Issue, W.SeqNumber, W.Primary_ID, W.Preferred_Addrline1, W.Preferred_Addrline2, W.Preferred_Addrline3, W.Preferred_City, W.Preferred_ProvinceState, W.Preferred_Postal_Code, W.Preferred_Country, I.Preferred_Country as Incoming_Country
    FROM #tmpNetRecords AS W
    INNER JOIN [Input].[GrossMailingRecords] AS I ON W.SeqNumber=I.SeqNumber
    WHERE ISNULL(W.Preferred_Country, '')<>ISNULL(I.Preferred_Country, '')
    AND I.Preferred_Country NOT IN ('Canada', 'CA', 'CAN')
    and not (isnull(I.Preferred_Country, '') = 'United States' AND isnull(W.Preferred_Country, '') = 'USA')
 
    -- Check Non-Canada/US records
    SELECT 'Non-Canada/US records' as Issue, W.SeqNumber, W.Primary_ID, W.Preferred_Addrline1, W.Preferred_Addrline2, W.Preferred_Addrline3, W.Preferred_City, W.Preferred_ProvinceState, W.Preferred_Postal_Code, W.Preferred_Country, I.Preferred_Country
    FROM #tmpNetRecords AS W
    INNER JOIN [Input].[GrossMailingRecords] AS I ON W.SeqNumber=I.SeqNumber
    WHERE ISNULL(W.Preferred_ProvinceState, '') NOT IN ('BC', 'AB', 'SK', 'MB', 'ON', 'QC', 'NB', 'PE', 'NS', 'NL', 'YT', 'NT', 'NU', '(Alberta)', '(Colombie-Britannique)', '(Manitoba)', '(Nouveau-Brunswick)', '(Terre-Neuve-et-Labrador)', '(Nouvelle-Écosse)', '(Nunavut)', '(Territoires du Nord-Ouest)', '(Ontario)', '(Île-du-Prince-Édouard)', '(Québec)', '(Saskatchewan)', '(Yukon)')
    AND ISNULL(W.Preferred_ProvinceState, '') NOT IN ('AA', 'AE', 'AL', 'AK', 'AP', 'AS', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'DC', 'FL', 'GA', 'GU', 'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME', 'MD', 'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ', 'NM', 'NY', 'NC', 'ND', 'MP', 'OH', 'OK', 'OR', 'PA', 'PR', 'RI', 'SC', 'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'VI', 'WA', 'WV', 'WI', 'WY')
    ORDER BY isnull(W.Preferred_Country, I.Preferred_Country)
 
    -- Check US/Foreign records
    SELECT 'US/Foreign records' as Issue, SeqNumber, Primary_ID, Priority, Segment, PackageVersion, DataPanel, Primary_Addressee, Preferred_Addrline1, Preferred_Addrline2, Preferred_City, Preferred_Postal_Code, Preferred_ProvinceState, Preferred_Country
    FROM #tmpNetRecords
    WHERE 
    ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL)
    AND
    (Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL))
    OR
    ((Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL)
    AND
    (Preferred_Country IS NOT NULL AND Preferred_Country <> 'Canada'))
    OR
    ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL)
    AND
    (Preferred_Country IS NOT NULL AND Preferred_Country <> 'Canada'))
    ORDER BY Preferred_Country, Preferred_ProvinceState, Preferred_City
 
    -- Ensure address lines do not contain postal code:
    SELECT 'Address lines contains Canadian postal code' as Issue, SeqNumber, Primary_ID, AddrCorrectionStatus, PackageVersion, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5, Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code
    FROM #tmpNetRecords
    WHERE (
      Preferred_Addrline1 LIKE '%[A-Z][0-9][A-Z]%' OR Preferred_Addrline1 LIKE '%[0-9][A-Z][0-9]%'
      OR Preferred_Addrline2 LIKE '%[A-Z][0-9][A-Z]%' OR Preferred_Addrline2 LIKE '%[0-9][A-Z][0-9]%'
      OR Preferred_Addrline3 LIKE '%[A-Z][0-9][A-Z]%' OR Preferred_Addrline3 LIKE '%[0-9][A-Z][0-9]%'
      OR Preferred_Addrline4 LIKE '%[A-Z][0-9][A-Z]%' OR Preferred_Addrline4 LIKE '%[0-9][A-Z][0-9]%'
      OR Preferred_Addrline5 LIKE '%[A-Z][0-9][A-Z]%' OR Preferred_Addrline5 LIKE '%[0-9][A-Z][0-9]%'
    )
 
    -- Ensure address lines do not contain city:
    SELECT 'Address lines contain city' as Issue, SeqNumber,Primary_ID, AddrCorrectionStatus, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5, Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code
    FROM #tmpNetRecords
    WHERE (
      Preferred_Addrline1 LIKE '%' + Preferred_City + '%' AND Preferred_Addrline1 NOT LIKE '%' + Preferred_City + '% Rd%' OR
      Preferred_Addrline2 LIKE '%' + Preferred_City + '%' AND Preferred_Addrline2 NOT LIKE '%' + Preferred_City + '% Rd%' OR
      Preferred_Addrline3 LIKE '%' + Preferred_City + '%' AND Preferred_Addrline3 NOT LIKE '%' + Preferred_City + '% Rd%' OR
      Preferred_Addrline4 LIKE '%' + Preferred_City + '%' AND Preferred_Addrline4 NOT LIKE '%' + Preferred_City + '% Rd%' OR
      Preferred_Addrline5 LIKE '%' + Preferred_City + '%'  AND Preferred_Addrline5 NOT LIKE '%' + Preferred_City + '% Rd%' 
    )
 
    -- Ensure address lines do not contain province
    SELECT 'Address lines contain province name' as Issue, SeqNumber,Primary_ID,X.Preferred_ProvinceState as [Matched Value], Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5, Preferred_City, W.Preferred_ProvinceState, Preferred_Postal_Code 
    FROM #tmpNetRecords W
    CROSS APPLY (SELECT distinct Province as [Preferred_ProvinceState] from [_Master_].dbo.tblProvinces) X
    CROSS APPLY string_split(W.Preferred_Addrline1,' ') Y
    where Y.[value] = X.Preferred_ProvinceState
 
    -- Ensure address lines do not contain province short form
    SELECT 'Address lines contain province short form' as Issue, SeqNumber,Primary_ID, X.Preferred_ProvinceState as [Matched Value], Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5, Preferred_City, W.Preferred_ProvinceState, Preferred_Postal_Code 
    FROM #tmpNetRecords W
    CROSS APPLY (SELECT distinct Preferred_ProvinceState from #tmpNetRecords where len(Preferred_ProvinceState)=2) X
    CROSS APPLY string_split(W.Preferred_Addrline1,' ') Y
    where Y.[value] = X.Preferred_ProvinceState
 
    -- Ensure Cities are not misspelled:
    SELECT 'Cities misspelled' as Issue, t.SeqNumber, Primary_ID, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_Addrline4, Preferred_Addrline5, Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code
    FROM #tmpNetRecords t
    LEFT JOIN Phase2_AddressCorrection.tmpCorrectedData AS AC ON t.SeqNumber=AC.SeqNumber
    LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON t.SeqNumber=NC.SeqNumber
    WHERE Preferred_City in (
      SELECT Preferred_City FROM #tmpNetRecords 
      GROUP BY Preferred_City
      HAVING COUNT(Preferred_City) < 4
    )  
    --and Preferred_City not in (SELECT distinct city FROM [_Master_].[dbo].[tblCityProvinceMap])
    and REPLACE(Preferred_City,'-',' ') not in (SELECT distinct REPLACE([Geographical Name],'-',' ') FROM [_Master_].[dbo].[Canada City Data] WHERE [Generic Category] in ('Populated Place','Administrative Area'))
    AND ISNULL(NC.Valid, ISNULL(AC.Valid, ''))='U'
    AND LEN(ISNULL(Preferred_Country, ''))=0
    ORDER BY Preferred_City
 
    -- Check LEN of address fields
    SELECT 'Address fields too long (over 46 char)' as Issue, SeqNumber, Primary_ID,
    [Preferred_Addrline1], len([Preferred_Addrline1]) as [Addrline 1 Length],
    [Preferred_Addrline2], len([Preferred_Addrline2]) as [Addrline 2 Length],
    [Preferred_Addrline3], len([Preferred_Addrline3])  as [Addrline 3 Length]
    FROM #tmpNetRecords
    WHERE len(isnull([Preferred_Addrline1], '')) > 46
    OR len(isnull([Preferred_Addrline2], '')) > 46
    OR len(isnull([Preferred_Addrline3], '')) > 46
 
    -- Check for 3+ names at the same address (possible sign of unit number error)
    SELECT 'Dupes 3+ names per address' as Issue, SeqNumber, Primary_ID, Priority, Segment, PackageVersion,
    Primary_Addressee, Primary_Salutation, Primary_Org_Name,
    W.Preferred_Addrline1, W.Preferred_Addrline2, Preferred_Addrline3, Preferred_City, Preferred_ProvinceState, W.Preferred_Postal_Code,
    AddrCorrectionStatus
    FROM [Phase4_FinalWork].Working W
    JOIN (
      SELECT Preferred_Addrline1, Preferred_Addrline2, Preferred_Postal_Code
      FROM (
        SELECT DISTINCT Primary_Last_Name, Preferred_Addrline1, isnull(Preferred_Addrline2, '') as Preferred_Addrline2, Preferred_Postal_Code
        FROM [Phase4_FinalWork].Working
        WHERE Left(REPLACE(Preferred_AddrLine1, ' ', ''),2) <> 'RR' AND Left(REPLACE(isnull(Preferred_AddrLine2,''), ' ', ''),2) <> 'RR'     
      ) A
      GROUP BY Preferred_Addrline1, Preferred_Addrline2, Preferred_Postal_Code
      HAVING COUNT(1) > 2
    ) AA on W.Preferred_Addrline1 + isnull(W.Preferred_Addrline2, '') + W.Preferred_Postal_Code  = AA.Preferred_Addrline1 + AA.Preferred_Addrline2 + AA.Preferred_Postal_Code
    ORDER BY AA.Preferred_Addrline1
 
    -- Find pairs of names that are dupes (sometimes are spelled in different ways but addressses are the same)
    SELECT distinct 'Dupes 2 names per address' as Issue, W.SeqNumber, w.Primary_ID, w.Priority,w.Primary_Addressee,w.VariableContent10,w.Primary_Org_Name,w.Preferred_Addrline1, w.LastGiftDate, w.LastGiftAmount, w.Preferred_Email1
    FROM #tmpNetRecords W
    INNER JOIN #tmpNetRecords X
    ON W.SeqNumber <> X.SeqNumber 
    and w.Preferred_Addrline1 = x.Preferred_Addrline1
    --and dbo.GETWORDNUM(W.Primary_Addressee,1,' ') = dbo.GETWORDNUM(X.Primary_Addressee,1,' ')
    WHERE w.Preferred_Addrline1 in (
    SELECT w.preferred_addrline1 
    FROM #tmpNetRecords w
    WHERE Left(REPLACE(w.Preferred_AddrLine1, ' ', ''),2) not in ('RR', 'GD','PO') AND Left(REPLACE(isnull(Preferred_AddrLine2,''),' ', ''),2) not in ('RR', 'GD','PO')
    GROUP BY w.Preferred_Addrline1
    HAVING COUNT(w.Preferred_Addrline1) = 2)
    EXCEPT
    --match dupes ON email
    SELECT distinct 'Dupes 2 names per address' as Issue, W.SeqNumber, w.Primary_ID,w.Priority,w.Primary_Addressee,w.variablecontent10,w.Primary_Org_Name,w.preferred_addrline1, w.LastGiftDate, w.LastGiftAmount, w.Preferred_Email1
    FROM #tmpNetRecords w
    WHERE Preferred_Addrline1 in (
    SELECT Preferred_Addrline1 FROM #tmpNetRecords
    WHERE Preferred_Email1 in (SELECT Preferred_Email1 FROM #tmpNetRecords GROUP BY Preferred_Email1 HAVING COUNT(Preferred_Email1) =2)
    GROUP BY Preferred_Addrline1
    HAVING COUNT(Preferred_Addrline1) =2 )
    --ORDER BY Preferred_Email1, w.Preferred_Addrline1,w.Primary_Addressee, w.Priority
    ORDER BY w.Preferred_Addrline1,w.Preferred_Email1,w.Primary_Addressee, w.Priority asc

  END
-- ******* SECTION 4 - Other ******* --
  BEGIN --BEGINS SECTION 4, ENDS 1782 
    -- Check "Proof" Quantities (SampleRecord) per segment, If missing 2 & 3, run 'Exec Phase4_FinalWork.uspFinalSamples 1'
    BEGIN 
      SELECT distinct samplerecord AS [Sample Record Category], COUNT(1) as [qty] FROM #tmpNetRecords
      GROUP BY samplerecord
      ORDER BY samplerecord
 
      SELECT 'Priority+Segment Missing Combinaton' as [Issue], priority, segment, COUNT(1) as Qty, sum(cast (samplerecord as int)) as SampleRecord
      FROM #tmpNetRecords
      GROUP BY priority, segment
      HAVING  sum(isnull(cast (samplerecord as int), 0)) = 0
      ORDER BY priority, segment
 
      -- Check "Proofs" Quantities (SampleRecord) per segment / DataPanel
      SELECT 'Priority+Segment+Datapanel Missing Combinaton' as [Issue], priority, segment, datapanel, COUNT(1) as Qty, sum(cast (samplerecord as int)) as SampleRecord
      FROM #tmpNetRecords
      GROUP BY priority, segment, datapanel
      HAVING  sum(isnull(cast (samplerecord as int), 0)) = 0
      ORDER BY priority, segment, datapanel
 
      -- Check "Proofs" Quantities (SampleRecord) per segment / Preferred_Language (Bilingual Campaigns)
      SELECT 'Priority+Segment+Language Missing Combinaton' as [Issue], priority, segment, Preferred_Language, COUNT(1) as Qty, sum(cast (samplerecord as int)) as SampleRecord
      FROM #tmpNetRecords
      GROUP BY priority, segment, Preferred_Language
      HAVING sum(isnull(cast (samplerecord as int), 0))  = 0
      ORDER BY priority, segment, Preferred_Language
 
      -- Check "Proofs" Quantities (SampleRecord) per segment / packagecode
      SELECT 'Priority+Segment+AppealCode Missing Combinaton' as [Issue], priority, segment, appealcode, COUNT(1) as Qty, sum(cast (samplerecord as int)) as SampleRecord
      FROM #tmpNetRecords
      GROUP BY priority, segment, appealcode
      HAVING  sum(isnull(cast (samplerecord as int), 0)) = 0
      ORDER BY priority, segment, appealcode
 
      -- Check "Proofs" Quantities (SampleRecord) per segment / packagecode
      SELECT 'Priority+Segment+AppealCode+PackageCode Missing Combinaton' as [Issue], priority, segment, appealcode, packagecode, COUNT(1) as Qty, sum(cast( samplerecord as int)) as SampleRecord
      FROM #tmpNetRecords
      GROUP BY priority, segment, appealcode, packagecode
      HAVING  sum(isnull(cast (samplerecord as int), 0)) = 0
      ORDER BY priority, segment, appealcode, packagecode
 
      -- Check "Proofs" Quantities (SampleRecord) per paragraphcode
      SELECT 'PackageVersion+DataPanel+ParagraphCode1+ParagraphCode2 Missing Combination' as [Issue], PackageVersion, DataPanel, ParagraphCode1, ParagraphCode2, COUNT(1) as Qty, sum(cast (samplerecord as int)) as SampleRecord
      FROM #tmpNetRecords
      GROUP BY PackageVersion, DataPanel, ParagraphCode1, ParagraphCode2
      HAVING  sum(isnull(cast (samplerecord as int), 0)) = 0
      ORDER BY PackageVersion, DataPanel, ParagraphCode1, ParagraphCode2
    END
 
    -- Duplicate Segment names per Appeal-Package-Source Combination -- MANDATORY FOR UHNF
    ;WITH cte as (
      SELECT segment, AppealCode, PackageCode, SourceCode, COUNT(1) as Qty FROM #tmpNetRecords GROUP BY segment, AppealCode, PackageCode, SourceCode
    )
    SELECT 'Review PackageCode Uniqueness' as [Issue], cte.* FROM cte JOIN (
    SELECT segment FROM cte GROUP BY segment HAVING COUNT(1) > 1 
    ) d ON cte.SEGMENT = d.SEGMENT
    ORDER BY Segment, AppealCode, PackageCode, SourceCode
 
    -- Check for duplicate package codes
    SELECT Distinct 'Review duplicate PackageCodes' as [Issue],Priority, Segment, PackageVersion, datapanel, AppealCode, PackageCode, SourceCode, Docket
    FROM (
      SELECT G.combined
      FROM (
        SELECT Distinct Priority, PackageVersion, datapanel, isnull(AppealCode,'')+isnull(PackageCode,'')+isnull(SourceCode,'') as Combined
        FROM #tmpNetRecords
        WHERE Segment not like '%SEED%'
        GROUP BY Priority, PackageVersion, datapanel, isnull(AppealCode,'')+isnull(PackageCode,'')+isnull(SourceCode,'')
      ) G 
      GROUP BY Combined
      HAVING COUNT(1) > 1
    ) C JOIN #tmpNetRecords N ON C.combined = isnull(AppealCode,'') + isnull(PackageCode,'') + isnull(SourceCode,'')
    ORDER BY AppealCode, PackageCode, SourceCode, PackageVersion, DataPanel, Priority
 
    -- Check Custom fields to see if currency formating is required - REMOVE '$', '.00' FROM any secondary asks
    ; WITH Lang AS (
      SELECT
        SeqNumber, 
        CASE 
          WHEN Preferred_Language='French' THEN 'F'
          WHEN Preferred_Language='English' THEN 'E'
          WHEN LEFT(Preferred_Language, 1)='F' THEN 'F'
          WHEN LEFT(Preferred_Language, 1)='E' THEN 'E'
          WHEN Custom1='French' THEN 'F'
          WHEN Custom1='English' THEN 'E'
          WHEN LEFT(Custom1, 1)='F' THEN 'F'
          WHEN LEFT(Custom1, 1)='E' THEN 'E'
          ELSE 'E'
        END AS [Lang]
      FROM #tmpNetRecords
    )
    SELECT DISTINCT [Lang], Preferred_Language, Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12 
    FROM #tmpNetRecords AS W
    INNER JOIN Lang AS L ON W.SeqNumber=L.SeqNumber
    WHERE (TRY_CAST(Custom2 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom2, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom2, '') NOT LIKE '%,%'))) OR ISNULL(Custom2, '') LIKE '%$%'
    OR (TRY_CAST(Custom3 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom3, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom3, '') NOT LIKE '%,%'))) OR ISNULL(Custom3, '') LIKE '%$%'
    OR (TRY_CAST(Custom4 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom4, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom4, '') NOT LIKE '%,%'))) OR ISNULL(Custom4, '') LIKE '%$%'
    OR (TRY_CAST(Custom5 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom5, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom5, '') NOT LIKE '%,%'))) OR ISNULL(Custom5, '') LIKE '%$%'
    OR (TRY_CAST(Custom6 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom6, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom6, '') NOT LIKE '%,%'))) OR ISNULL(Custom6, '') LIKE '%$%'
    OR (TRY_CAST(Custom7 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom7, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom7, '') NOT LIKE '%,%'))) OR ISNULL(Custom7, '') LIKE '%$%'
    OR (TRY_CAST(Custom8 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom8, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom8, '') NOT LIKE '%,%'))) OR ISNULL(Custom8, '') LIKE '%$%'
    OR (TRY_CAST(Custom9 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom9, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom9, '') NOT LIKE '%,%'))) OR ISNULL(Custom9, '') LIKE '%$%'
    OR (TRY_CAST(Custom10 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom10, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom10, '') NOT LIKE '%,%'))) OR ISNULL(Custom10, '') LIKE '%$%'
    OR (TRY_CAST(Custom11 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom11, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom11, '') NOT LIKE '%,%'))) OR ISNULL(Custom11, '') LIKE '%$%'
    OR (TRY_CAST(Custom12 AS money) >= 1000 AND ((Lang='F' AND ISNULL(Custom12, '') NOT LIKE '% %') OR (Lang='E' AND ISNULL(Custom12, '') NOT LIKE '%,%'))) OR ISNULL(Custom12, '') LIKE '%$%'
    ORDER BY Custom1 DESC

    -- ***Cornerstone Scanline*** - Reverse check scanline date
    SELECT Distinct 
      Docket, 
      min(scanline) as [Min Scanline], 
      max(scanline) as [Max Scanline], 
      dateadd(DAYOFYEAR, cast(REPLACE(substring(scanline, 3, 4),' ', '') as int), 
      DATEFROMPARTS(year(getdate())-1, 12, 31)) as DateNum
    FROM #tmpNetRecords
    WHERE isnumeric(replace(scanline, ' ', '')) > 0
    GROUP BY Docket, dateadd(DAYOFYEAR, cast(REPLACE(substring(scanline, 3, 4),' ', '') as int), DATEFROMPARTS(year(getdate())-1, 12, 31))
 
    -- Check for repeating scanlines in recent client projects
    exec uspClientScanlineQC
 
    -- Check for Blank Scanlines
    SELECT * FROM #tmpNetRecords WHERE scanline is null
 
    -- Check for duplicate scanlines
    SELECT Scanline, COUNT(1) AS [Qty]
    FROM #tmpNetRecords
    GROUP BY Scanline
    HAVING COUNT(1) > 1
 
    -- Check VariableContent2
    SELECT SeqNumber, Primary_ID, Primary_First_Name, Primary_Middle_Name, VariableContent2,Primary_Addressee
    FROM #tmpNetRecords
    WHERE ISNULL(Primary_First_Name, 'AAAAA') <> ISNULL(VariableContent2, 'BBBBB') AND
    ISNULL(Primary_Middle_Name, '') <> ISNULL(VariableContent2, '') AND
    ISNULL(VariableContent2, 'BBBBB') not like Primary_First_Name + ' &%' AND
    ISNULL(VariableContent2, 'BBBBB') not like '% & ' + Primary_First_Name
 
    --Check for (name in bracket) in VariableContent2
    SELECT
      'Varcount2 - Verify name with brackets' as Issue, SeqNumber, Primary_ID, Preferred_Language, Primary_Salutation, Primary_Addressee, Primary_Salutation, VariableContent1,
      VariableContent2,
      LTRIM(RTRIM(
        SUBSTRING(Primary_Addressee,
              CHARINDEX('(', Primary_Addressee) + 1,
              CHARINDEX(')', Primary_Addressee) - CHARINDEX('(', Primary_Addressee) - 1)
      )) AS bracketname,
      CASE 
        WHEN CHARINDEX(
          LTRIM(RTRIM(SUBSTRING(Primary_Addressee,
                CHARINDEX('(', Primary_Addressee) + 1,
                CHARINDEX(')', Primary_Addressee) - CHARINDEX('(', Primary_Addressee) - 1)
          )),
          VariableContent2
        ) > 0
        AND VariableContent2 LIKE '% %'
        THEN 'exists'
        ELSE 'not found'
      END AS result
    FROM #tmpNetRecords
    WHERE Primary_Addressee LIKE '%(%)%'
    ORDER BY 
      result ASC,
      bracketname
 
    -- Check VariableContent2 truncated names
    SELECT SeqNumber, Primary_Addressee, Primary_Salutation, VariableContent1, Primary_First_Name, Primary_Middle_Name, VariableContent2
    FROM #tmpNetRecords
    WHERE ISNULL(Primary_First_Name, 'AAAAA') <> ISNULL(VariableContent2, 'BBBBB') AND
      ISNULL(Primary_Middle_Name, '') <> ISNULL(VariableContent2, '') AND
    ISNULL(VariableContent2, 'BBBBB') not like Primary_First_Name + ' &%' AND
    ISNULL(VariableContent2, 'BBBBB') not like '% & ' + Primary_First_Name 
    AND Primary_First_Name like VariableContent2 + ' %' and len(REPLACE(REPLACE(Primary_First_Name, VariableContent2 + ' ', ''), '.', '')) > 1
 
    -- Verify all LMKF files were applied
    select fileshortcode,RIGHT([path], CHARINDEX('\', REVERSE([path])) - 1) as 'File Name', RecordsSource as 'Records Source', RecordsImported as 'Records Imported'
    , MP.[killed] as 'Removed'
    from _Master_.dbo.tblDocketFile m
    left join 
      (
        select filename, count(1) AS FileCount from .vwMPSupressedByID s
        left join input.SuppressionRecords i
        on s.Primary_ID = i.Primary_ID
        group by filename
      ) x 
      on m.fileshortcode = x.FileName
    left join (Select count(1) as [killed],substring(MergePurgeReason,charindex('_K',MergePurgeReason,0)+1,3) as [Kfile] from P3W where mergepurgestatus = 'Suppressed' group by substring(MergePurgeReason,charindex('_K',MergePurgeReason,0)+1,3) ) MP ON MP.[Kfile] = m.fileshortcode
    where fkDocketNumber = (select top 1 left(DB_NAME(),5))
    and type = 'Suppression'
 
END
