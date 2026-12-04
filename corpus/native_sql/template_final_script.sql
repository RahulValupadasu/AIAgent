USE []
RETURN
 
/*
===============================================================
--Note-- Make sure to Archive Phase1 and Phase4 at the end
===============================================================
 
***** HOW TO USE Final Script DOCUMENT *****
 
1. DO NOT EDIT THIS DOCUMENT, MAKE A COPY INTO EACH CAMPAIGN.
2. Only retain code that applies, delete all other code to not cause confusion.
3. Section 1 - Client Specific Codes, only keep the code for the client that you are working on, if it does not apply delete it.
4. Section 2 - Final Work Codes, paste any final updates here.
 
*/
 
 
----- * Section 1 - Client Specific Codes * -----
BEGIN
  -------- * CNHF Specific * --------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% CNHF %')
  BEGIN
    --Canadian seeds add 'Canada'
    SELECT SeqNumber, [Priority], Segment, Preferred_ProvinceState, Preferred_Country
    FROM Seeds
    WHERE Preferred_ProvinceState IN ('BC', 'AB', 'SK', 'MB', 'ON', 'QC', 'NB', 'PE', 'NS', 'NL', 'YT', 'NT', 'NU')
 
    /*
    UPDATE Seeds SET Preferred_Country='Canada'
    WHERE Preferred_ProvinceState IN ('BC', 'AB', 'SK', 'MB', 'ON', 'QC', 'NB', 'PE', 'NS', 'NL', 'YT', 'NT', 'NU')
    */
 
    -- Adjust location for samples
    /*
    UPDATE Samples SET Preferred_City='Washington', 
      Preferred_ProvinceState='DC', 
      Preferred_Postal_Code='20001', 
      Primary_Addressee='Mr. John Sample'
    WHERE Preferred_ProvinceState IN ('BC', 'AB', 'SK', 'MB', 'ON', 'QC', 'NB', 'PE', 'NS', 'NL', 'YT', 'NT', 'NU')
    */
 
 
    -- NCOA Fields:
    --Carrier Route
    --Delivery Point
    --Delivery Point Check Digit
    --NCOA Return code
 
    SELECT DISTINCT W.SeqNumber, Custom7, Custom8, Custom9, Custom10,
      NC.CARRIER_ROUTE, NC.DELIVERY_POINT, 
      LEFT(NC.DPV, 1) AS DPV,
      NC.NCOA
    FROM P4W AS W
    INNER JOIN dbo.NCOA_OUT AS NC ON W.SeqNumber=NC.SeqNumber
 
    /*
    UPDATE W SET W.Custom7=NC.CARRIER_ROUTE, 
      W.Custom8=NC.DELIVERY_POINT, 
      W.Custom9=LEFT(NC.DPV, 1),
      W.Custom10=NC.NCOA
    FROM P4W AS W
    INNER JOIN dbo.NCOA_OUT AS NC ON W.SeqNumber=NC.SeqNumber
    */
 
 
    -- Scanlines:
    --exec uspCreateFinderScanlineCNHF 'M' --Scanline creation for donors
    --exec uspCreateFinderScanlineCNHF 'L' --Scanline creation for lists
 
 
    --Seeds and Samples Scanline, use a generic Custom11 field of 49999999999 and build scanlines for seeds and samples including check digit
    /*
    UPDATE Seeds SET Custom11=49999999999
    UPDATE Samples SET Custom11=49999999999
 
    -- Seeds
    ; WITH [Raw] AS (
      SELECT SeqNumber, 
        Custom11 AS FINDER,
        REPLACE(REPLACE(REPLACE(AppealCode, '_', ''), '-', ''), ' ', '') AS APPEAL,
        REPLACE(REPLACE(REPLACE(PackageCode, '_', ''), '-', ''), ' ', '') AS PACKAGE
      FROM Seeds    
    ),
    Components AS (
      SELECT *,
        APPEAL + RIGHT('XXXXXX', 13-LEN(APPEAL)-LEN(PACKAGE)) + PACKAGE AS APPEALPACKAGE
      FROM [Raw]
    ),
    CheckDigit AS (
      SELECT *,
        TRY_CAST(dbo.fnCNHF_CheckDigit(FINDER + APPEALPACKAGE) as varchar(2)) AS CheckDigit
      FROM Components
    )
    UPDATE W SET W.Scanline=FINDER + '  ' + CheckDigit + '  ' + APPEALPACKAGE
    FROM Seeds AS W          
    INNER JOIN CheckDigit AS X ON W.SeqNumber=X.SeqNumber

    -- Samples
    ; WITH [Raw] AS (
      SELECT SeqNumber, 
        Custom11 AS FINDER,
        REPLACE(REPLACE(REPLACE(AppealCode, '_', ''), '-', ''), ' ', '') AS APPEAL,
        REPLACE(REPLACE(REPLACE(PackageCode, '_', ''), '-', ''), ' ', '') AS PACKAGE
      FROM Samples    
    ),
    Components AS (
      SELECT *,
        APPEAL + RIGHT('XXXXXX', 13-LEN(APPEAL)-LEN(PACKAGE)) + PACKAGE AS APPEALPACKAGE
      FROM [Raw]
    ),
    CheckDigit AS (
      SELECT *,
        TRY_CAST(dbo.fnCNHF_CheckDigit(FINDER + APPEALPACKAGE) as varchar(2)) AS CheckDigit
      FROM Components
    )
    UPDATE W SET W.Scanline=FINDER + '  ' + CheckDigit + '  ' + APPEALPACKAGE
    FROM Samples AS W            
    INNER JOIN CheckDigit AS X ON W.SeqNumber=X.SeqNumber
    */
  END
 
  -------- * ACF Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% ACF %')
  BEGIN
    --1449284  DM24HR08  DM24HR08-MDT  000000000001449284 00DM24HR08 00MDT
    --SEEDSBLAKELY105  DM24HR08  DM24HR08-D  NULL
    --SAMP000014  DM24HR08  DM24HR08-DT  NULL
    SELECT Primary_ID,  AppealCode,PackageCode, REPLICATE('0', 18-LEN(Primary_ID)) + Primary_ID 
    +char(9)+REPLICATE('0', 10-LEN(appealcode)) + appealcode
    +char(9)+REPLICATE('0', 5-len(replace(PackageCode,appealcode+'-' ,''))) + replace(PackageCode,appealcode+'-' ,'') as S 
    FROM Phase4_FinalWork.seeds
 
    /*
    --scanline for seeds/samples
    update Seeds SET Scanline = REPLICATE('0', 18-LEN(Primary_ID)) + Primary_ID 
    +char(9)+REPLICATE('0', 10-LEN(appealcode)) + appealcode
    +char(9)+REPLICATE('0', 5-len(replace(PackageCode,appealcode+'-' ,''))) + replace(PackageCode,appealcode+'-' ,'')
 
    update Samples SET Scanline = REPLICATE('0', 18-LEN(Primary_ID)) + Primary_ID 
    +char(9)+REPLICATE('0', 10-LEN(appealcode)) + appealcode
    +char(9)+REPLICATE('0', 5-len(replace(PackageCode,appealcode+'-' ,''))) + replace(PackageCode,appealcode+'-' ,'')
    */
 
 
    -- Varcont3 initial of last name
    SELECT DISTINCT LEFT(PRIMARY_LAST_NAME,1) FROM P4W
    SELECT DISTINCT LEFT(PRIMARY_LAST_NAME,1) FROM Seeds
    SELECT DISTINCT LEFT(PRIMARY_LAST_NAME,1) FROM Samples
 
    /*
    UPDATE P4W SET VariableContent3 = LEFT(PRIMARY_LAST_NAME,1)+'.' 
    UPDATE Seeds SET VariableContent3 = LEFT(PRIMARY_LAST_NAME,1)+'.' 
    UPDATE Samples SET VariableContent3 = LEFT(PRIMARY_LAST_NAME,1)+'.' 
    */
  END
 
  -------- * CRS Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% CRS %')
    BEGIN
    -- Build Seeds/Samples Scanline & Custom12
    SELECT DISTINCT Scanline, Custom12 FROM Phase4_FinalWork.Seeds
    SELECT DISTINCT Scanline, Custom12 FROM Phase4_FinalWork.Samples
 
    /*
    UPDATE S
    SET 
    Scanline = REPLACE(W.Scanline, W.Primary_ID, '9999999'),
    Custom12 = REPLACE(W.Custom12, W.Primary_ID, '9999999')
    FROM Phase4_FinalWork.Seeds S INNER JOIN Phase4_FinalWork.Working W
    ON S.OriginalSeqNumber = W.SeqNumber
 
    UPDATE S
    SET 
    Scanline = REPLACE(W.Scanline, W.Primary_ID, '9999999'),
    Custom12 = REPLACE(W.Custom12, W.Primary_ID, '9999999')
    FROM Phase4_FinalWork.Samples S INNER JOIN Phase4_FinalWork.Working W
    ON S.OriginalSeqNumber = W.SeqNumber
    */
  END
 
  -------- * MOD Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% MODC %')
  BEGIN
    -- Build Scanline for Seeds/Samples
 
    SELECT SeqNumber, Custom11, Scanline FROM Phase4_FinalWork.Seeds
    SELECT SeqNumber, Custom11, Scanline FROM Phase4_FinalWork.Samples
 
    UPDATE Seeds SET Scanline = NULL --Fresh run
    UPDATE Samples SET Scanline = NULL --Fresh run
 
    ;WITH SeedsCTE AS (
      SELECT
        Seqnumber,
        UPPER(
          ISNULL(Primary_ID,'') + ' ' +
          REPLACE(ISNULL(AppealCode,''),'-','') + ' ' +
          REPLICATE('0', 5 - LEN(ISNULL(SourceCode,''))) + ISNULL(SourceCode,'') + ' ' +
          REPLICATE('0', 5 - LEN(ISNULL(PackageCode,''))) + ISNULL(PackageCode,'')
        ) AS Scanline
      FROM Seeds
    )
    SELECT * FROM SeedsCTE
    /*
    UPDATE S
    SET Scanline = C.Scanline
    FROM Seeds S
    JOIN SeedsCTE C ON S.Seqnumber = C.Seqnumber;
    */
    ;WITH SamplesCTE AS (
      SELECT
        Seqnumber,
        UPPER(
          ISNULL(Primary_ID,'') + ' ' +
          REPLACE(ISNULL(AppealCode,''),'-','') + ' ' +
          REPLICATE('0', 5 - LEN(ISNULL(SourceCode,''))) + ISNULL(SourceCode,'') + ' ' +
          REPLICATE('0', 5 - LEN(ISNULL(PackageCode,''))) + ISNULL(PackageCode,'')
        ) AS Scanline
      FROM samples
    )
    SELECT * FROM SamplesCTE
    /*
    UPDATE S
    SET Scanline = C.Scanline
    FROM Samples S
    JOIN SamplesCTE C ON S.Seqnumber = C.Seqnumber;
    */
  END
 
  -------- * SBF Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% SBF %')
  BEGIN
    -- Build Scanline for Seeds/Samples
 
    SELECT TOP 1 SeqNumber, Custom11, Scanline FROM P4W
    SELECT SeqNumber, Custom11, Scanline FROM Seeds
    SELECT SeqNumber, Custom11, Scanline FROM Samples
 
    /*
    update seeds set Scanline = '9999999999 '+REPLICATE('0',15-len(AppealCode))+AppealCode+' '+REPLICATE('0',7-len(PackageCode))+PackageCode,custom12 = null,custom11 = null
    update Samples set Scanline ='9999999999 '+REPLICATE('0',15-len(AppealCode))+AppealCode+' '+REPLICATE('0',7-len(PackageCode))+PackageCode,custom12 = null,custom11 = null
    */
 
    /*For uplifts Do not split Addressee. They can have > 46*/
  END
 
  -------- * BCCHF Specific * -------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% BCCHF %')
  BEGIN
    --- Build Scanline for Donors
    SELECT Primary_ID, AppealCode, PackageCode, custom9, Scanline,
    Primary_ID+' '+AppealCode+' '+PackageCode+' '+custom9
    FROM Phase4_FinalWork.Working
 
    /*
    UPDATE Phase4_FinalWork.Working
    SET Scanline = Primary_ID+' '+AppealCode+' '+PackageCode+' '+custom9
    */
  END
 
  -------- * DC Specific * ----------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% DC %')
    BEGIN
    -- Varcont4 Emails
    UPDATE W SET W.VariableContent4=
      CASE
        ---  Organizations:
        --OrganizationName@gmail.com (xyzwidgets@gmail.com)
        WHEN Primary_Org_Name IS NOT NULL
          AND Primary_Addressee IS NULL
        THEN LOWER(dbo.udf_StripChars(Primary_Org_Name, DEFAULT)) + '@gmail.com'

        ---  We have multiple people: (Mary & Bob Smith)
        --FirstNameANDFirstNameLastName@gmail.com (maryandbobsmith@gmail.com)
        WHEN LEN(FirstNames)>0
          AND LEN(LastName)>0
          AND LEN(SecondFirstNames)>0
          AND LEN(SecondLastName)>0
          AND LastName=SecondLastName
        THEN LOWER(dbo.udf_StripChars(FirstNames +  + 'and' + SecondFirstNames + SecondLastName, DEFAULT)) + '@gmail.com'

        WHEN LEN(FirstNames)>0
          --AND LEN(LastName)>0[13174F - SBF Patient Acquisition 1 DB Clean Up]
          AND LEN(SecondFirstNames)>0
          AND LEN(SecondLastName)>0
          AND LastName<>SecondLastName
        THEN LOWER(dbo.udf_StripChars(FirstNames + LastName + 'and' + SecondFirstNames + SecondLastName, DEFAULT)) + '@gmail.com'

        ---  We have both first and last name:
        --FirstNameLastName@gmail.com (johnsmith@gmail.com)
 
        ---  We have a first initial and last name: 
        --InitialLastName@gmail.com (jsmith@gmail.com)
        WHEN LEN(FirstNames)>0
          AND LEN(LastName)>0
        THEN LOWER(dbo.udf_StripChars(FirstNames + LastName, DEFAULT)) + '@gmail.com'

        ELSE 
        --  We only have a last name:
        --LastName@gmail.com (smith@gmail.com)
        CASE
          WHEN LEN(FirstNames)>0 
            OR LEN(Initials)>0 
            OR LEN(LastName)>0
            OR LEN(Suffix)>0
          THEN LOWER(dbo.udf_StripChars(FirstNames + Initials + LastName + Suffix, DEFAULT)) + '@gmail.com'
 
          ELSE LOWER(dbo.udf_StripChars(Primary_Addressee, DEFAULT)) + '@gmail.com'
        END
      END
    FROM Phase4_FinalWork.Working AS W
    LEFT JOIN Phase1_Cleansing.NameSplit_Output AS N ON W.SeqNumber=N.SeqNumber
    WHERE Preferred_Email1 is null
    --VariableContent4 IS NULL
 
    select * from P4W where VariableContent4 is not null and Preferred_Email2 is not null
    select * from P4W where VariableContent4 is not null and Preferred_Email1 is not null
 
 
    -- Build Scanline for Seeds/Samples
    update W set Scanline =
    Right('000000000000'+Replace(Replace(w.Primary_ID,'-',''),' ',''), 12) + ' ' +
 
    Right('000000000000'+Replace(Replace(substring(i.AppealCode, 1, 10),'-',''),' ',''), 12) + ' ' +
 
    Right('00000'+Replace(Replace(substring(i.AppealCode, 15, 4),'-',''),' ',''), 5) + ' ' +
 
    Right('00000'+Replace(Replace(substring(i.AppealCode, 12, 3),'-',''),' ',''), 5)
    from samples W
    inner join Input.GrossMailingRecords I on W.OriginalSeqNumber = I.SeqNumber
 
 
    update W set Scanline =
    Right('000000000000'+Replace(Replace(w.Primary_ID,'-',''),' ',''), 12) + ' ' +
 
    Right('000000000000'+Replace(Replace(substring(i.AppealCode, 1, 10),'-',''),' ',''), 12) + ' ' +
 
    Right('00000'+Replace(Replace(substring(i.AppealCode, 15, 4),'-',''),' ',''), 5) + ' ' +
 
    Right('00000'+Replace(Replace(substring(i.AppealCode, 12, 3),'-',''),' ',''), 5)
    from Seeds W
    inner join Input.GrossMailingRecords I on W.OriginalSeqNumber = I.SeqNumber
  END
 
  -------- * HSF Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% HSF %')
  BEGIN
    -- Format Scanline/Primary_ID for Seeds/Samples
    select scanline from seeds
    select scanline from samples
    /*
    UPDATE Seeds SET Scanline='999 999 999 9999', Primary_ID='99999999'
    UPDATE Samples SET Scanline='999 999 999 9999', Primary_ID='99999999'
    */
  END
 
  -------- * OFB Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% OFB %')
  BEGIN
    -- Scanline for seeds and samples
    SELECT Scanline, Segment, PackageCode, FundCode, Primary_Import_ID, AppealCode, 
      Primary_Import_ID + ' ' + FundCode + ' ' + AppealCode + ' ' + Primary_Import_ID + [dbo].[fnOFB_CheckDigit](Primary_Import_ID)
    FROM Phase4_FinalWork.Seeds
 
    /*
    UPDATE Phase4_FinalWork.Seeds SET Primary_Import_ID='99999999'
    UPDATE Phase4_FinalWork.Samples SET Primary_Import_ID='99999999'
 
    UPDATE Phase4_FinalWork.Seeds SET Scanline=Primary_Import_ID + ' ' + FundCode + ' ' + AppealCode + ' ' + PackageCode + ' ' + Primary_Import_ID + [dbo].[fnOFB_CheckDigit](Primary_Import_ID)
    UPDATE Phase4_FinalWork.Samples SET Scanline=Primary_Import_ID + ' ' + FundCode + ' ' + AppealCode + ' ' + PackageCode + ' ' + Primary_Import_ID + [dbo].[fnOFB_CheckDigit](Primary_Import_ID)
    */
  END
 
  -------- * GSC Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% GSC %')
  BEGIN
    -- Review client seeds, check if they are also a donor - remove the seed record
    SELECT SeqNumber, Primary_ID, Primary_Import_ID, Primary_Addressee, Primary_First_Name, Primary_Last_Name, Preferred_Addrline1, Preferred_Postal_Code
    FROM Phase4_FinalWork.Seeds
    WHERE Priority=99
    ORDER BY Primary_Last_Name
 
    SELECT SeqNumber, Primary_ID, Primary_Import_ID, Primary_Addressee, Primary_First_Name, Primary_Last_Name, Preferred_Addrline1, Preferred_Postal_Code
    FROM Phase4_FinalWork.Working 
    WHERE Primary_Import_ID IN ('01665-593-0001013050', '01665-079-0026788', '01665-079-0033937', '01665-079-0000167037')
    OR (
      Primary_Last_Name IN ('Butler', 'Wellwood', 'MacPhee', 'Wong')
      AND Primary_First_Name IN ('David', 'Cathy', 'Richard', 'Genevieve')
    )
    ORDER BY Primary_Last_Name
 
 
    -- Blakely Seeds - change salutation to first name only
    /*
    UPDATE Phase4_FinalWork.Seeds SET Primary_Salutation=Primary_First_Name,
      VariableContent1=Primary_First_Name
    WHERE Priority=98
    */
  END
 
  -------- * CHF Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% CHF %')
    BEGIN
    -- Build Scanline
    SELECT SeqNumber, Priority, Segment, Scanline, Primary_ID, AppealCode, PackageCode,
      CASE
        WHEN Primary_ID IS NOT NULL THEN '*' + Primary_ID + '$I' + AppealCode + '*' 
        WHEN Primary_ID IS NULL THEN '*0$I' + AppealCode + '$I' + PackageCode + '*'
        ELSE NULL
      END
    FROM Phase4_FinalWork.Working
    WHERE Scanline IS NULL
    ORDER BY Priority
 
    /*
    UPDATE Phase4_FinalWork.working SET 
      Scanline=
        CASE
          WHEN Primary_ID IS NOT NULL THEN '*' + Primary_ID + '$I' + AppealCode + '*' 
          WHEN Primary_ID IS NULL THEN '*0$I' + AppealCode + '$I' + PackageCode + '*'
          ELSE NULL
        END
    WHERE Scanline IS NULL
 
    UPDATE Seeds SET Scanline='*99999$I' + AppealCode + '*'
    UPDATE Samples SET Scanline='*99999$I' + AppealCode + '*'
 
    --Anonymize Custom11 as per custom11 in Phase 4   ( Use Primary_ID 99999)
    UPDATE Seeds SET custom11='99999<TAB>' + AppealCode + '<TAB>' + Packageversion
    UPDATE Samples SET custom11='99999<TAB>' + AppealCode + '<TAB>' + Packageversion
    */
  END
 
  -------- * KHP Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% KHP %')
    BEGIN
    SELECT VariableContent3 FROM Seeds
    SELECT VariableContent3 FROM Samples
 
    -- Seeds/Samples - Apply fully spelled out province name to <VarCont3>
    /*
    UPDATE Seeds SET VariableContent3=
      CASE 
        WHEN Preferred_ProvinceState='AB' THEN 'Alberta'
        WHEN Preferred_ProvinceState='BC' THEN 'British Columbia' 
        WHEN Preferred_ProvinceState='MB' THEN 'Manitoba' 
        WHEN Preferred_ProvinceState='NB' THEN 'New Brunswick'
        WHEN Preferred_ProvinceState='NL' THEN 'Newfoundland and Labrador'
        WHEN Preferred_ProvinceState='NT' THEN 'Northwest Territories'
        WHEN Preferred_ProvinceState='NS' THEN 'Nova Scotia' 
        WHEN Preferred_ProvinceState='NU' THEN 'Nunavut' 
        WHEN Preferred_ProvinceState='ON' THEN 'Ontario' 
        WHEN Preferred_ProvinceState='PE' THEN 'Prince Edward Island'
        WHEN Preferred_ProvinceState='QC' THEN 'Quebec'
        WHEN Preferred_ProvinceState='SK' THEN 'Saskatchewan' 
        WHEN Preferred_ProvinceState='YT' THEN 'Yukon'
        ELSE Preferred_ProvinceState
      END
 
    UPDATE Samples SET VariableContent3=
      CASE 
        WHEN Preferred_ProvinceState='AB' THEN 'Alberta'
        WHEN Preferred_ProvinceState='BC' THEN 'British Columbia' 
        WHEN Preferred_ProvinceState='MB' THEN 'Manitoba' 
        WHEN Preferred_ProvinceState='NB' THEN 'New Brunswick'
        WHEN Preferred_ProvinceState='NL' THEN 'Newfoundland and Labrador'
        WHEN Preferred_ProvinceState='NT' THEN 'Northwest Territories'
        WHEN Preferred_ProvinceState='NS' THEN 'Nova Scotia' 
        WHEN Preferred_ProvinceState='NU' THEN 'Nunavut' 
        WHEN Preferred_ProvinceState='ON' THEN 'Ontario' 
        WHEN Preferred_ProvinceState='PE' THEN 'Prince Edward Island'
        WHEN Preferred_ProvinceState='QC' THEN 'Quebec'
        WHEN Preferred_ProvinceState='SK' THEN 'Saskatchewan' 
        WHEN Preferred_ProvinceState='YT' THEN 'Yukon'
        ELSE Preferred_ProvinceState
      END
    */
  END
 
  -------- * WWF Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% WWF %')
    BEGIN
    -- Build Scanline for Seeds/Samples
    SELECT SeqNumber, Scanline,'999999999'  + ' ' + AppealCode + ' ' + REPLACE(PackageCode, '-', '')  + ' ' + dbo.fnWWF_CheckDigit ('999999999'  +  Appealcode +  replace(packagecode,'-','')) 
    FROM Seeds
 
    SELECT SeqNumber, Scanline,'999999999'  + ' ' + AppealCode + ' ' + REPLACE(PackageCode, '-', '')  + ' ' + dbo.fnWWF_CheckDigit ('999999999'  +  Appealcode +  replace(packagecode,'-','')) 
    FROM Samples
 
    /*
    UPDATE Seeds SET Scanline='999999999'  + ' ' + AppealCode + ' ' + REPLACE(PackageCode, '-', '')  + ' ' + dbo.fnWWF_CheckDigit ('999999999'  +  Appealcode +  replace(packagecode,'-',''))
    UPDATE Samples SET Scanline='999999999'  + ' ' + AppealCode + ' ' + REPLACE(PackageCode, '-', '')  + ' ' + dbo.fnWWF_CheckDigit ('999999999'  +  Appealcode +  replace(packagecode,'-',''))
    */
  END
 
END 
----- * End of Section 1 - Client Specific Codes * -----
 
 
----- * Section 2 - Final Work Codes * -----
 
-- Blank out VariableContent6 & VariableContent7 for all records
SELECT DISTINCT VariableContent6, VariableContent7
FROM Phase4_FinalWork.Working
 
/*
UPDATE Phase4_FinalWork.Working
SET VariableContent6 = NULL,
VariableContent7 = NULL
*/
 
-- Blank out VariableContent10 for Seeds
SELECT SeqNumber, VariableContent10 , VariableContent9
FROM Phase4_FinalWork.Seeds
 
/*
UPDATE Phase4_FinalWork.Seeds
SET VariableContent10 = NULL, VariableContent9 = NULL
*/
 
-- Blank out VariableContent10 for Samples
SELECT SeqNumber, VariableContent10, VariableContent9
FROM Phase4_FinalWork.Samples
 
/*
UPDATE Phase4_FinalWork.Samples
SET VariableContent10 = NULL, VariableContent9 = NULL
*/
 
 
 
--------------------------HOW TO: SAMPLE SELECTION ROUTINE--------------------------
/*
AQUISITIONS (SAMPLES ARE NOT PRESENT AT INPUT):
--usage at input (before any work): EXEC input.uspInputSamples 0 
--usage at phase4 (after all datawork is finalized): exec Phase4_FinalWork.uspFinalSamples 0
 
uspInputSamples will populate a table [PROOFRECORDS] with seqnumbers and a breakdown of each critera that match specific seletions, 
in the process each time the samples are reset to 0, then new ones are selected and marked as 1.
It will select the bare minimum (6 samples per package) while filling all the distinct programming we have in the data (read: packageversion,datapanel,segment,priority, paragraphcodes(1-4), appealcode)
 
uspFinalSamples will then be executed at the end of datawork, it will iterate through all the samplerecords that remained from input -> phase4 and mark them as [PROPGATED] = 1 in [PROOFRECORDS] table.
it will then go through each selection criteria and check if a record made it to the phase4, or if it no longers qualified for the criteria, EX: longest printable field, if it doesnt qualify or didn't propogate, it will find a replacement record. (this ensures that all criterias are fulfilled at the end.)
 
 
REGULAR DONOR JOBS (SAMPLES ALREADY PRESENT AT INPUT):
--usage at phase4 (after all datawork is finalized): exec Phase4_FinalWork.uspFinalSamples 1
 
This routine will consider a samplerecord = 1 over samplerecord = 0 for all categories (ensures that the client can recieve the samples they had at IPR)
This routine will create a new table called [PROOFRECORDS], and fill in all the selection criterias with records that exist in phase4.
It will select the bare minimum (6 samples per package) while filling all the distinct programming we have in the data (read: packageversion,datapanel,segment,priority, paragraphcodes(1-4), appealcode)
 
BREAKDOWN OF THE SAMPLECODES:
records that are not a sample: samplerecord = 0
records that made it to the end and didnt qualify to be a sample: samplerecord = 1
records that made it to the end and qualified to be a sample: samplerecord = 2
records that weren't a sample at input but became a sample at phase4: samplerecord = 3
*/
------------------------------------------------------------------------------------
 
 
-- Select Proofs for Seeds/Samples
EXEC [Phase4_FinalWork].[uspSeedsSamples]
 
 
-- Check if sample 2 & 3 are present in the data. If missing 2 & 3, run 'Exec Phase4_FinalWork.uspFinalSamples 1'
SELECT distinct samplerecord, count(1) as [qty] from Phase4_FinalWork.Working
group by samplerecord
order by samplerecord
 
 
 
 
-- Late identified dupes - update phase3, remove phase4
SELECT SeqNumber, Priority, Docket, Primary_Addressee, VariableContent10, Preferred_Addrline1, Preferred_Addrline2, Preferred_Postal_Code
FROM Phase4_FinalWork.Working
WHERE SeqNumber IN ('')
ORDER BY Preferred_Postal_Code, Priority
 
/*
UPDATE Phase3_MergePurge.Working SET MergePurgeStatus='Duplicate', MergePurgeReason='Duplicate record (Individual): ###' WHERE SeqNumber=###
DELETE FROM Phase4_FinalWork.Working WHERE SeqNumber IN ('')
*/
 
-- PUSH NAMES TO ARCHIVE WHEN ISSUING PRODUCTION DATA
-- Get the client ID
SELECT pkClientID, ClientName, ClientShortName
FROM [_Master_].dbo.tblClients
WHERE [ClientShortName]=dbo.GETWORDNUM(DB_NAME(), 3, ' ')
 
-- Add ClientID to EXEC below:
EXEC [Phase4_FinalWork].[uspUpdateRepository] #
 
-- APPLY LAST MINUTE KILL FILE
SELECT distinct filename FROM Input.SuppressionRecords
SELECT * FROM Phase4_FinalWork.Working
WHERE Primary_ID IN
(SELECT Primary_ID FROM Input.SuppressionRecords)
OR Primary_Import_ID IN
(SELECT Primary_Import_ID FROM Input.SuppressionRecords)
 
/*
UPDATE W3
SET MergePurgeStatus = 'Suppressed',
MergePurgeReason = 'Suppressed (Unique) by: ' + SR.SeqNumber
FROM Phase3_MergePurge.Working W3
INNER JOIN Input.SuppressionRecords SR ON W3.Primary_ID = SR.Primary_ID
INNER JOIN Phase4_FinalWork.Working W4 ON W4.Primary_ID = W3.Primary_ID
 
DELETE FROM Phase4_FinalWork.Working
WHERE Seqnumber IN
(SELECT Seqnumber FROM Phase3_MergePurge.Working WHERE MergePurgeStatus = 'Suppressed')
*/
 
-- Pull Manual Kill file for Prime (include Canvass)
SELECT DISTINCT W.Primary_ID AS CNID1, W.PackageVersion AS PTP, PN.CANVASS, PN.XNUM, PN.FULLNAME1, PN.COMPANY1, PN.ADDR1, PN.ADDR2, PN.POSTAL
FROM Phase3_MergePurge.Working AS W
INNER JOIN Input.SuppressionRecords AS K ON W.Primary_ID=K.Primary_ID
INNER JOIN [BEAS07\RELIC].[Prime-Blakely Data Sharing].dbo.tblNetRecordsFromPrime AS PN ON W.Primary_ID=PN.CNID1 
AND PN.Docket IN (SELECT DISTINCT DOCKET FROM P4W)
WHERE W.MergePurgeReason NOT LIKE 'Survivor'
ORDER BY PN.CANVASS
