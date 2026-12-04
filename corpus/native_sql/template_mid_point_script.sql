USE []
RETURN
 
/*
===============================================================
--Note-- Make sure to Archive Phase1 and Phase4 at the end
===============================================================
***** HOW TO USE Mid-Point Script DOCUMENT *****
 
1. DO NOT EDIT THIS DOCUMENT, MAKE A COPY INTO EACH CAMPAIGN.
2. Only retain code that applies, delete all other code to not cause confusion.
3. Section 1 - Client Specific Codes, only keep the code for the client that you are working on, if it does not apply delete it.
4. Section 2 - All Purpose Codes, if it does not apply delete it.
 
*/
 
 
-- IF PUSH TO ARCHIVE TIMES OUT AFTER NAME CLEANUP, RUN THIS:
-- Get the client ID, substitute for # below:
SELECT pkClientID, ClientName, ClientShortName
FROM [_Master_].dbo.tblClients
WHERE [ClientShortName]=dbo.GETWORDNUM(DB_NAME(), 3, ' ')
 
-- Update Repository after Phase1
/*
EXEC [dbo].[uspUpdateRepository] #, 1, 1, 'Phase1_Cleansing'
*/
 
 
----- * Section 1 - Client Specific Codes * -----
BEGIN
  -------- * SBF Specific * ---------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% SBF %')
  BEGIN
    -- PY1,2,3,4: WHEN INSTRUCTED IN THE DATA INSTRUCTIONS ONLY, Revert the addresses as provided in the data
    SELECT W.Primary_ID, W.SeqNumber, NC.NCOA, 
      W.Primary_Addressee, W.VariableContent10, 
      W.Primary_Org_Name, W.VariableContent9,
      W.Primary_Salutation,
      W.Preferred_Addrline1, W.Preferred_Addrline2, W.Preferred_Addrline3, W.Preferred_Addrline4, W.Preferred_Addrline5, 
      W.Preferred_City, W.Preferred_ProvinceState, W.Preferred_Postal_Code,
      I.Primary_Addressee, I.Primary_Org_Name, I.Primary_Salutation,
      I.Preferred_Addrline1, I.Preferred_Addrline2, I.Preferred_Addrline3, I.Preferred_Addrline4, I.Preferred_Addrline5, 
      I.Preferred_City, I.Preferred_ProvinceState, I.Preferred_Postal_Code
    FROM Phase4_FinalWork.Working AS W
    INNER JOIN Input.GrossMailingRecords AS I ON W.SeqNumber=I.SeqNumber
    LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W.SeqNumber=NC.SeqNumber
    WHERE W.[Priority] between 1 and 4
    AND (
      ISNULL(W.Preferred_Addrline1, '')<>ISNULL(I.Preferred_Addrline1, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline2, '')<>ISNULL(I.Preferred_Addrline2, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline3, '')<>ISNULL(I.Preferred_Addrline3, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline4, '')<>ISNULL(I.Preferred_Addrline4, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline5, '')<>ISNULL(I.Preferred_Addrline5, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Primary_Org_Name, '')<>ISNULL(I.Primary_Org_Name, '') COLLATE Latin1_General_BIN
      OR W.VariableContent9 IS NOT NULL
    )
 
    /*
    UPDATE W SET W.Primary_Org_Name=I.Primary_Org_Name,
      W.VariableContent9=NULL,
      W.Preferred_Addrline1=I.Preferred_Addrline1,
      W.Preferred_Addrline2=I.Preferred_Addrline2,
      W.Preferred_Addrline3=I.Preferred_Addrline3,
      W.Preferred_Addrline4=I.Preferred_Addrline4,
      W.Preferred_Addrline5=I.Preferred_Addrline5
    FROM Phase4_FinalWork.Working AS W
    INNER JOIN Input.GrossMailingRecords AS I ON W.SeqNumber=I.SeqNumber
    LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W.SeqNumber=NC.SeqNumber
    WHERE W.[Priority] between 1 and 4
    AND (
      ISNULL(W.Preferred_Addrline1, '')<>ISNULL(I.Preferred_Addrline1, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline2, '')<>ISNULL(I.Preferred_Addrline2, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline3, '')<>ISNULL(I.Preferred_Addrline3, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline4, '')<>ISNULL(I.Preferred_Addrline4, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Preferred_Addrline5, '')<>ISNULL(I.Preferred_Addrline5, '') COLLATE Latin1_General_BIN
      OR ISNULL(W.Primary_Org_Name, '')<>ISNULL(I.Primary_Org_Name, '') COLLATE Latin1_General_BIN
      OR W.VariableContent9 IS NOT NULL
    )
    */
  END
 
  -------- * CRS Specific * ------------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% CRS %')
  BEGIN
    -- Check that VariableContent2 was built for everyone who has Primary_Salutation "Ch re donatrice" and VariableContent1 is NULL
    SELECT SeqNumber, Primary_Addressee, VariableContent10, Primary_Salutation, VariableContent1, VariableContent2
    FROM Phase4_FinalWork.Working
    WHERE Primary_Salutation in ('Ch re donatrice','Cher donateur')
  END

  -------- * DC Specific * ----------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% DC %')
  BEGIN
    --Before we UPDATE the Scanline it seems that we need to put the scanline into Custom11
    Select SeqNumber, Scanline, Custom11 ,
    LEFT(Scanline, 3) + ' ' + LEFT(RIGHT(Scanline,10),3) +' '+ LEFT(RIGHT(Scanline,7),3) +' '+ RIGHT(Scanline, 4)
    from [Phase4_FinalWork].[Working]
 
    /*
    UPDATE [Phase4_FinalWork].[Working]
    SET Custom11 = LEFT(Scanline, 3) + ' ' + LEFT(RIGHT(Scanline,10),3) +' '+ LEFT(RIGHT(Scanline,7),3) +' '+ RIGHT(Scanline, 4)
 
    --Clear Scanline
    UPDATE [Phase4_FinalWork].[Working]
    SET Scanline = NULL
    */
 
    -- **STOP STOP STOP **
    -- *** UPDATE MAILDATE FOR SCANLINE ***
    --MONTH DAY YEAR
    Declare @MailDate datetime = '12-31-2026'
 
    -- Update Scanline
    -- We changed what we feed into the scanline due to multiple sources
    SELECT -- top 10
    SeqNumber,
    --LEFT(SeqNumber,5),
    dbo.fnCornerstone_Scanline(@MailDate, 1, ROW_NUMBER() OVER(ORDER BY SeqNumber)) as NewScanline
    --Scanline,
    into #tmpScanline
    from [Phase4_FinalWork].[Working]
    --WHERE Scanline IS NULL
 
    /*
    UPDATE W
    SET W.Scanline = S.NewScanline
    FROM Phase4_FinalWork.Working W join #tmpScanline S on W.SeqNumber = S.SeqNumber
    --WHERE W.Scanline IS NULL
    */
 
 
    -- Split Appeal Code
 
    SELECT
    AppealCode,packagecode,sourcecode,
    substring(AppealCode,1,10)  as AppealCode,
    substring(AppealCode,12,3) as SourceCode,
    substring(AppealCode,15,4) as PackageCode
    FROM Phase4_FinalWork.Working
 
    /*
    UPDATE Phase4_FinalWork.Working
    SET
    PackageCode = substring(AppealCode,15,4),
    SourceCode = substring(AppealCode,12,3),
    AppealCode = substring(AppealCode,1,10) 
    */
 
 
    -- UPDATE Varcont3 DC
    SELECT 
    SeqNumber,
    AppealCode,
    PackageCode,
    SourceCode,
    AppealCode+'-'+SourceCode+'-'+PackageCode as Varcont3,
    VariableContent3
    FROM Phase4_FinalWork.Working
 
 
    /*
    UPDATE [Phase4_FinalWork].[Working]
    SET VariableContent3 = AppealCode+'-'+SourceCode+'-'+PackageCode 
    */
 
 
    -- Check Primary_Addressee to ensure it dioes not contain Preferred_Addrline1/2/3
    SELECT
    SeqNumber, Primary_ID, Primary_Addressee, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3
    FROM Phase4_FinalWork.Working
    WHERE Primary_Addressee LIKE '%'+nullif(Preferred_Addrline1,'')+'%' OR Primary_Addressee LIKE '%'+nullif(Preferred_Addrline2,'')+'%' OR Primary_Addressee LIKE '%'+nullif(Preferred_Addrline3,'')+'%'
 
    /*
    UPDATE Phase4_FinalWork.Working
    SET Preferred_Addrline1 = Preferred_Addrline2,
    Preferred_Addrline2 = Preferred_Addrline3,
    Preferred_Addrline3 = NULL
    WHERE Primary_Addressee LIKE '%'+nullif(Preferred_Addrline1,'')+'%' OR Primary_Addressee LIKE '%'+nullif(Preferred_Addrline2,'')+'%' OR Primary_Addressee LIKE '%'+nullif(Preferred_Addrline3,'')+'%' 
    */
  END
 
  -------- * OFB Specific * ----------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% OFB %')
  BEGIN
    --Attn in incoming address being moved after AC 
    SELECT W.SeqNumber, W.Preferred_Addrline1, W.Preferred_Addrline2, I.Preferred_Addrline1 AS IN_Addr1, I.Preferred_Addrline2 AS IN_Addr2,
      I.Preferred_Addrline1 AS NEW_Addr1, LEFT(W.Preferred_Addrline1, CASE WHEN PATINDEX('% Attn: %', W.Preferred_Addrline1)-1 < 0 THEN PATINDEX('% Attn: %', W.Preferred_Addrline1) ELSE PATINDEX('% Attn: %', W.Preferred_Addrline1)-1 END) AS NEW_Addr2
    FROM Phase4_FinalWork.Working AS W
    INNER JOIN Input.GrossMailingRecords AS I ON W.SeqNumber=I.SeqNumber
    WHERE LEFT(I.Preferred_Addrline1,4)='Attn' AND LEFT(W.Preferred_Addrline1,4)<>'Attn'
    AND LEN(ISNULL(W.Preferred_Addrline2, ''))=0
 
    /*
    UPDATE W SET W.Preferred_Addrline1=I.Preferred_Addrline1,
      W.Preferred_Addrline2=LEFT(W.Preferred_Addrline1, CASE WHEN PATINDEX('% Attn: %', W.Preferred_Addrline1)-1 < 0 THEN PATINDEX('% Attn: %', W.Preferred_Addrline1) ELSE PATINDEX('% Attn: %', W.Preferred_Addrline1)-1 END)
    FROM Phase4_FinalWork.Working AS W
    INNER JOIN Input.GrossMailingRecords AS I ON W.SeqNumber=I.SeqNumber
    WHERE LEFT(I.Preferred_Addrline1,4)='Attn' AND LEFT(W.Preferred_Addrline1,4)<>'Attn'
    */
  END
 
  -------- * HSF Specific * ----------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% HSF %')
  BEGIN
    -- NOTE: THIS NEEDS TO BE RUN AT PHASE3 - Roll back to Phase3 and preserve the dupes identified previously (if need be)
    -- Roll back to Phase3 to restore client seeds that were duped out
    SELECT SeqNumber, Primary_ID, MergePurgeStatus, MergePurgeReason
    FROM Phase3_MergePurge.Working
    WHERE MergePurgeStatus<>'Survivor'
    AND (
      Primary_ID LIKE '%SEED%'
      OR Primary_ID='31113184'
    )
 
    /*
    UPDATE Phase3_MergePurge.Working SET MergePurgeStatus='Survivor', MergePurgeReason=NULL
    WHERE MergePurgeStatus<>'Survivor'
    AND (
      Primary_ID LIKE '%SEED%'
      OR Primary_ID='31113184'
    )
    */
  END
 
  -------- * KHP Specific * ----------------------------------------------------------------------------------------------------------------------
  IF EXISTS (SELECT 1 WHERE DB_NAME() LIKE '% KHP %')
    BEGIN
    -- Apply fully spelled out province name to <VarCont3>
    SELECT Preferred_ProvinceState, VariableContent3, COUNT(*)
    FROM Phase4_FinalWork.Working
    WHERE Preferred_ProvinceState IS NOT NULL
    GROUP BY Preferred_ProvinceState, VariableContent3
    ORDER BY Preferred_ProvinceState
 
    /*
    UPDATE Phase4_FinalWork.Working SET VariableContent3=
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
    WHERE Preferred_ProvinceState IS NOT NULL
    */
  END
END 
----- * End of Section 1 - Client Specific Codes * -----
 
----- * Section 2 - All Purpose Codes * -----
 
 
-- Make sure Kill File applied ID Purge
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
 
-- Check that First Name component exists in Addressee
select Primary_ID, Primary_Import_ID, Primary_Addressee, Primary_Salutation, Primary_First_Name,Primary_Middle_Name, Primary_Last_Name ,Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name 
from Phase4_FinalWork.Working
where 
replace(Primary_Addressee, ' and ',' & ') not like '%'+replace(Primary_First_Name,' and ',' & ')+'%' and
replace(Primary_Addressee, ' and ',' & ') not like '%'+replace(Spouse_First_Name,' and ',' & ')+'%'
 
-- Check for incorrect VariableContent10
select Primary_ID, Primary_Import_ID, Primary_Addressee, VariableContent10, Primary_Salutation, Primary_First_Name,Primary_Middle_Name, Primary_Last_Name ,Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name 
from Phase4_FinalWork.Working
WHERE VariableContent10 like '%&%' OR VariableContent10 like '% and %'
 
-- Double Titles
select Primary_ID, Primary_Import_ID, Primary_Addressee, VariableContent10, Primary_Salutation, Primary_First_Name,Primary_Middle_Name, Primary_Last_Name ,Spouse_First_Name, Spouse_Middle_Name, Spouse_Last_Name 
from Phase4_FinalWork.Working
WHERE Primary_Addressee like '%Mr.%Mr.%' OR Primary_Addressee like '%Ms.%Ms.%' OR Primary_Addressee like '%Mrs.%Mrs.%' OR
Primary_Addressee like '%Dr.%Dr.%' OR Primary_Addressee like '%Mme.%Mme.%' OR VariableContent10 like '%Mr.%Mr.%' OR 
Primary_Addressee like '%Ms.%Ms.%' OR VariableContent10 like '%Mrs.%Mrs.%' OR VariableContent10 like '%Dr.%Dr.%' OR 
VariableContent10 like '%Mme.%Mme.%'
 
--Check that there are no 0.00 asks, negative asks or duplicated asks
SELECT * FROM Phase4_FinalWork.Working
WHERE Ask1 <= 0 OR Ask2 <= 0 OR Ask3 <= 0 OR Ask4 <= 0 OR MonthlyAsk1 <= 0 OR MonthlyAsk2 <= 0 OR MonthlyAsk3 <= 0 OR MonthlyAsk4 <= 0
OR Ask1=Ask2 OR Ask2=Ask3 OR Ask1=Ask3 OR Ask1=Ask4 OR Ask2=Ask4 OR Ask3=Ask4
 
/*
UPDATE Phase4_FinalWork.Working
SET Ask4 = NULL
WHERE Ask4 = 0
*/
 
-- Check for any asks over 10,000
SELECT
SeqNumber, Primary_ID, Ask1, Ask2, Ask3, Ask4
FROM Phase4_FinalWork.Working
WHERE Ask1 >= 10000 OR Ask2 >= 10000 OR Ask3 >= 10000 OR Ask4 >= 10000
 
-- Check Organizations that are flagged as Individuals (UPDATE all clients, except DC, LHSF, SMHF, UHNF & LPC) please add more clients here if you find
SELECT Primary_ID, Primary_Key_Indicator, Primary_Org_Name, Primary_Addressee, Primary_Salutation, VariableContent1 
FROM Phase4_FinalWork.Working
WHERE (Primary_Key_Indicator <> 'O' OR Primary_Key_Indicator IS NULL) and Primary_Org_Name IS NOT NULL AND Primary_Addressee IS NULL
 
/*
UPDATE Phase4_FinalWork.Working
SET Primary_Key_Indicator = 'O'
WHERE (Primary_Key_Indicator <> 'O' OR Primary_Key_Indicator IS NULL) and Primary_Org_Name IS NOT NULL AND Primary_Addressee IS NULL
*/
 
-- Check Individuals that are flagged as Organizations (UPDATE all clients, except DC, LHSF, SMHF, UHNF & LPC) please add more clients here if you find
SELECT Primary_ID, Primary_Key_Indicator, Primary_Org_Name, Primary_Addressee, Primary_Salutation, VariableContent1 
FROM Phase4_FinalWork.Working
WHERE (Primary_Key_Indicator <> 'I' OR Primary_Key_Indicator IS NULL) and Primary_Org_Name IS NULL
 
/*
UPDATE Phase4_FinalWork.Working
SET Primary_Key_Indicator = 'I'
WHERE (Primary_Key_Indicator <> 'I' OR Primary_Key_Indicator IS NULL) and Primary_Org_Name IS NULL
*/
 
-- Check C/O in addressline for Repository recall
SELECT Primary_ID, Primary_Key_Indicator, VariableContent9, VariableContent10, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Primary_Addressee, Primary_Salutation, VariableContent1 
FROM Phase4_FinalWork.Working
WHERE (VariableContent9 = Preferred_Addrline1 OR VariableContent10 = Preferred_Addrline1 OR Primary_Org_Name = Preferred_Addrline1)
AND (Preferred_Addrline1 LIKE '%c/o%' OR Preferred_Addrline2 LIKE '%c/o%' OR Preferred_Addrline3 LIKE '%c/o%')
 
/*
UPDATE Phase4_FinalWork.Working
SET Preferred_Addrline1 = Preferred_Addrline2,
Preferred_Addrline2 = Preferred_Addrline3,
Preferred_Addrline3 = Preferred_Addrline4,
Preferred_Addrline4 = Preferred_Addrline5,
Preferred_Addrline5 = NULL
WHERE ((VariableContent9 = Preferred_Addrline1) OR
(VariableContent10 = Preferred_Addrline1) OR
(Primary_Org_Name = Preferred_Addrline1))
AND (Preferred_Addrline1 LIKE '%c/o%' OR Preferred_Addrline2 LIKE '%c/o%' OR Preferred_Addrline3 LIKE '%c/o%')
*/
  
-- Check C/O in addressline for Repository recall
SELECT Primary_ID, Primary_Key_Indicator, VariableContent9, VariableContent10, Preferred_Addrline1, 
ISNULL(LTRIM(RTRIM(REPLACE(Preferred_Addrline1,ISNULL(VariableContent10,VariableContent9),''))),Preferred_Addrline1),
Preferred_Addrline2, Preferred_Addrline3, Primary_Addressee, Primary_Salutation, VariableContent1 
FROM Phase4_FinalWork.Working
WHERE (Preferred_Addrline1 LIKE '%c/o%' OR Preferred_Addrline2 LIKE '%c/o%' OR Preferred_Addrline3 LIKE '%c/o%')
AND (VariableContent9 IS NOT NULL OR VariableContent10 IS NOT NULL)
 
/*
UPDATE Phase4_FinalWork.Working
SET Preferred_Addrline1 = ISNULL(LTRIM(RTRIM(REPLACE(Preferred_Addrline1,ISNULL(VariableContent10,VariableContent9),''))),Preferred_Addrline1)
WHERE (Preferred_Addrline1 LIKE '%c/o%' OR Preferred_Addrline2 LIKE '%c/o%' OR Preferred_Addrline3 LIKE '%c/o%')
AND (VariableContent9 IS NOT NULL OR VariableContent10 IS NOT NULL)
*/
 
-- Ensure Address Correction was applied
SELECT W4.SeqNumber, W4.[Preferred_AddrLine1], W4.[Preferred_AddrLine2], W4.[Preferred_City], W4.[Preferred_ProvinceState], W4.[Preferred_Postal_Code], W4.[Preferred_Country], W4.AddrCorrectionStatus,
  ISNULL(NC.[ADD], ISNULL(AC.[ADD], NULL)) AS [ADD], 
  ISNULL(NC.[ADD2], ISNULL(AC.[ADD2], NULL)) AS [ADD2], 
  ISNULL(NC.[CITY], ISNULL(AC.[CITY], NULL)) AS [CITY],
  ISNULL(NC.[PROV], ISNULL(AC.[PROV], NULL)) AS [PROV], 
  ISNULL(NC.[PC], ISNULL(AC.[PC], NULL)) AS [PC], 
  ISNULL(NC.[COUNTRY], ISNULL(AC.[COUNTRY], NULL)) AS [COUNTRY],  
  W1.Preferred_Country AS W1_Preferred_Country
FROM [Phase4_FinalWork].Working W4 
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
 
/*
UPDATE W4 SET W4.Preferred_Addrline1=ISNULL(NC.[ADD], ISNULL(AC.[ADD], NULL)),
  W4.Preferred_Addrline2=ISNULL(NC.[ADD2], ISNULL(AC.[ADD2], NULL)),
  W4.Preferred_City=ISNULL(NC.[CITY], ISNULL(AC.[CITY], NULL)), 
  W4.Preferred_ProvinceState=ISNULL(NC.[PROV], ISNULL(AC.[PROV], NULL)),
  W4.Preferred_Postal_Code=ISNULL(NC.[PC], ISNULL(AC.[PC], NULL)),
  W4.Preferred_Country=IIF(W1.Preferred_Country IN ('Canada', 'CAN', 'CA'), NULL, W1.Preferred_Country)
FROM [Phase4_FinalWork].Working W4 
LEFT JOIN [Phase2_AddressCorrection].tmpCorrectedData AC on W4.SeqNumber = AC.SeqNumber
LEFT JOIN [Phase2_AddressCorrection].tmpNCOA_Data NC on W4.SeqNumber = NC.SeqNumber
LEFT JOIN [Phase1_Cleansing].Working W1 ON W4.SeqNumber = W1.SeqNumber
WHERE ISNULL(NC.NCOA, '') NOT IN ('AB', 'ABC', 'AF', 'AFC', 'AI', 'AIC')
*/
 
-- Ensure NCOA was applied (if applicable)
SELECT W4.SeqNumber, W4.Preferred_Addrline1, W4.Preferred_Addrline2, W4.Preferred_Addrline3, W4.Preferred_City, W4.Preferred_ProvinceState, W4.Preferred_Postal_Code,
  NC.* 
FROM [Phase4_FinalWork].Working W4 
LEFT JOIN [Phase2_AddressCorrection].tmpNCOA_Data NC on W4.SeqNumber = NC.SeqNumber
WHERE ISNULL(NCOA, '') IN ('AB', 'ABC', 'AF', 'AFC', 'AI', 'AIC')
AND (
  ISNULL(W4.[Preferred_AddrLine1], '') <> ISNULL([ADD], '') OR
  ISNULL(W4.[Preferred_AddrLine2], '') <> ISNULL([ADD2], '') OR
  ISNULL(W4.[Preferred_City], '') <> ISNULL([CITY], '') OR
  ISNULL(W4.[Preferred_ProvinceState], '') <> ISNULL([PROV], '') OR
  ISNULL(W4.[Preferred_Postal_Code], '') <> ISNULL([PC], '') 
)
 
-- Apply the NCOA changes only - NO AC
/*
UPDATE W4 SET W4.Preferred_Addrline1=NC.[ADD], 
  W4.Preferred_Addrline2 = IIF(LEN(ISNULL(NC.ADD2, ''))=0, NULL, NC.ADD2),
  W4.Preferred_Addrline3 = NULL, 
  W4.Preferred_Addrline4 = NULL,
  W4.Preferred_Addrline5 = NULL,
  W4.Preferred_City = IIF(LEN(ISNULL(NC.CITY, ''))=0, NULL, NC.CITY), 
  W4.Preferred_ProvinceState = IIF(LEN(ISNULL(NC.PROV, ''))=0, NULL, NC.PROV),
  W4.Preferred_Postal_Code=
    CASE
      WHEN NC.COUNTRY='US' THEN 
        CASE 
          WHEN LEN(NC.PC)=9 THEN LEFT(NC.PC,5) + '-' + RIGHT(NC.PC,4)
          WHEN LEN(NC.PC)=4 THEN '0' + NC.PC
          ELSE IIF(LEN(ISNULL(NC.PC, ''))=0, NULL, NC.PC)
        END
      ELSE IIF(LEN(ISNULL(NC.PC, ''))=0, NULL, NC.PC)
    END, 
  W4.Preferred_Country=
    CASE 
      WHEN NC.COUNTRY NOT IN ('CA', 'US') THEN dbo.fnInitCap(NC.COUNTRY)
      WHEN NC.COUNTRY='US' THEN 'USA'
      ELSE NULL
    END
FROM Phase4_FinalWork.Working AS W4
INNER JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W4.SeqNumber=NC.SeqNumber
WHERE ISNULL(NC.NCOA, '') IN ('AB', 'ABC', 'AF', 'AFC', 'AI', 'AIC')
*/
 
-- Check for US records missing country 
SELECT SeqNumber, Preferred_Addrline1, Preferred_Addrline2, Preferred_Addrline3, Preferred_City, Preferred_ProvinceState, Preferred_Postal_Code, Preferred_Country
FROM [Phase4_FinalWork].Working 
WHERE Preferred_ProvinceState NOT IN ('BC', 'AB', 'SK', 'MB', 'ON', 'QC', 'NB', 'PE', 'NS', 'NL', 'YT', 'NT', 'NU')
AND Preferred_ProvinceState IN ('AA', 'AE', 'AL', 'AK', 'AP', 'AS', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'DC', 'FL', 'GA', 'GU', 'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME', 'MD', 'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ', 'NM', 'NY', 'NC', 'ND', 'MP', 'OH', 'OK', 'OR', 'PA', 'PR', 'RI', 'SC', 'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'VI', 'WA', 'WV', 'WI', 'WY', 'Alabama', 'Alaska', 'American Samoa', 'Arizona', 'Arkansas', 'California', 'Colorado', 'Connecticut', 'Delaware', 'District of Columbia', 'Florida', 'Georgia', 'Hawaii', 'Idaho', 'Illinois', 'Indiana', 'Iowa', 'Kansas', 'Kentucky', 'Louisiana', 'Maine', 'Maryland', 'Massachusetts', 'Michigan', 'Minnesota', 'Mississippi', 'Missouri', 'Montana', 'Nebraska', 'Nevada', 'New Hampshire', 'New Jersey', 'New Mexico', 'New York', 'North Carolina', 'North Dakota', 'Northern Mariana Is', 'Ohio', 'Oklahoma', 'Oregon', 'Pennsylvania', 'Puerto Rico', 'Rhode Island', 'South Carolina', 'South Dakota', 'Tennessee', 'Texas', 'Utah', 'Vermont', 'Virginia', 'Virgin Islands', 'Washington', 'West Virginia', 'Wisconsin', 'Wyoming')
AND LEN(ISNULL(Preferred_Country, ''))=0
 
/*
UPDATE Phase4_FinalWork.Working SET Preferred_Country='USA'
WHERE Preferred_ProvinceState NOT IN ('BC', 'AB', 'SK', 'MB', 'ON', 'QC', 'NB', 'PE', 'NS', 'NL', 'YT', 'NT', 'NU')
AND Preferred_ProvinceState IN ('AA', 'AE', 'AL', 'AK', 'AP', 'AS', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'DC', 'FL', 'GA', 'GU', 'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY', 'LA', 'ME', 'MD', 'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ', 'NM', 'NY', 'NC', 'ND', 'MP', 'OH', 'OK', 'OR', 'PA', 'PR', 'RI', 'SC', 'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'VI', 'WA', 'WV', 'WI', 'WY', 'Alabama', 'Alaska', 'American Samoa', 'Arizona', 'Arkansas', 'California', 'Colorado', 'Connecticut', 'Delaware', 'District of Columbia', 'Florida', 'Georgia', 'Hawaii', 'Idaho', 'Illinois', 'Indiana', 'Iowa', 'Kansas', 'Kentucky', 'Louisiana', 'Maine', 'Maryland', 'Massachusetts', 'Michigan', 'Minnesota', 'Mississippi', 'Missouri', 'Montana', 'Nebraska', 'Nevada', 'New Hampshire', 'New Jersey', 'New Mexico', 'New York', 'North Carolina', 'North Dakota', 'Northern Mariana Is', 'Ohio', 'Oklahoma', 'Oregon', 'Pennsylvania', 'Puerto Rico', 'Rhode Island', 'South Carolina', 'South Dakota', 'Tennessee', 'Texas', 'Utah', 'Vermont', 'Virginia', 'Virgin Islands', 'Washington', 'West Virginia', 'Wisconsin', 'Wyoming')
AND LEN(ISNULL(Preferred_Country, ''))=0
*/
 
-- Apply standard post AC fixes
EXEC [Phase4_FinalWork].[uspStandardAddressFixups]
 
-- RUN INTER/INTRA REPORT and SUPPRESSION DETAILS REPORT BEFORE REMOVING FOREIGN
-- Check for Foreign
SELECT SeqNumber, Priority, Segment, PackageVersion, DataPanel, Primary_Addressee, Preferred_Addrline1, Preferred_Addrline2, Preferred_City, Preferred_Postal_Code, Preferred_ProvinceState, Preferred_Country
FROM Phase4_FinalWork.Working
WHERE ISNULL(Preferred_Country, 'AAA')<>'USA'
AND (
  ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL))
  OR ((Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL) AND (Preferred_Country IS NOT NULL)) 
  OR ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_Country IS NOT NULL))
  OR Preferred_Country IS NOT NULL
)
ORDER BY Preferred_Country
 
--DELETE FOREIGN
/*
UPDATE Phase1_Cleansing.Working SET CleansingStatus = 'Removed - Foreign'
WHERE 
SeqNumber IN (
  SELECT SeqNumber 
  FROM Phase4_FinalWork.Working
  WHERE ISNULL(Preferred_Country, 'AAA')<>'USA'
  AND (
    ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL))
    OR ((Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL) AND (Preferred_Country IS NOT NULL)) 
    OR ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_Country IS NOT NULL))
    OR Preferred_Country IS NOT NULL
  )
)
 
DELETE FROM Phase4_FinalWork.Working
WHERE SeqNumber IN (
  SELECT SeqNumber 
  FROM Phase1_Cleansing.Working
  WHERE  CleansingStatus = 'Removed - Foreign'
)
*/
 
-- RUN INTER/INTRA REPORT and SUPPRESSION DETAILS REPORT BEFORE REMOVING US
-- Check for US
SELECT SeqNumber, Priority, Segment, PackageVersion, DataPanel, Primary_Addressee, Preferred_Addrline1, Preferred_Addrline2, Preferred_City, Preferred_Postal_Code, Preferred_ProvinceState, Preferred_Country
FROM Phase4_FinalWork.Working
WHERE ISNULL(Preferred_Country, 'AAA')='USA'
AND (
  ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL))
  OR ((Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL) AND (Preferred_Country IS NOT NULL)) 
  OR ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_Country IS NOT NULL))
)
ORDER BY Preferred_Country
 
--DELETE US
/*
UPDATE Phase1_Cleansing.Working SET CleansingStatus = 'Removed - US'
WHERE 
SeqNumber IN (
  SELECT SeqNumber 
  FROM Phase4_FinalWork.Working
  WHERE ISNULL(Preferred_Country, 'AAA')='USA'
  AND (
    ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL))
    OR ((Preferred_ProvinceState not in (SELECT distinct [ProvinceShort] FROM [_Master_].[dbo].[tblProvinces]) OR Preferred_ProvinceState IS NULL) AND (Preferred_Country IS NOT NULL)) 
    OR ((Preferred_Postal_Code not like '[A-Z][0-9]%' OR Preferred_Postal_Code IS NULL) AND (Preferred_Country IS NOT NULL))
  )
)
 
DELETE FROM Phase4_FinalWork.Working
WHERE SeqNumber IN (
  SELECT SeqNumber 
  FROM Phase1_Cleansing.Working
  WHERE  CleansingStatus = 'Removed - US'
)
*/
 
-- RUN INTER/INTRA REPORT and SUPPRESSION DETAILS REPORT BEFORE REMOVING UNMAILABLE
-- Unmailable records - probably fine to remove
SELECT W4.SeqNumber, Priority, Segment, PackageVersion, DataPanel, Primary_Addressee, 
  Preferred_Addrline1, Preferred_Addrline2, Preferred_City, Preferred_Postal_Code, Preferred_ProvinceState, Preferred_Country
FROM Phase4_FinalWork.Working AS W4
LEFT JOIN Phase2_AddressCorrection.tmpCorrectedData AS AC ON W4.SeqNumber=AC.SeqNumber
LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W4.SeqNumber=NC.SeqNumber
WHERE ISNULL(NC.Valid, ISNULL(AC.Valid, '')) NOT IN ('C', 'V')
AND LEN(ISNULL(W4.Preferred_Country, ''))=0 
AND (
  ISNULL(Preferred_Postal_Code,'') = ''
  OR (ISNULL(Preferred_Addrline1, '') = '' AND SUBSTRING(Preferred_Postal_Code, 2, 1)<>'0')
  OR (ISNULL(Preferred_Addrline1, '') = '' AND ISNULL(Preferred_City, '') = '')
  OR (ISNULL(Preferred_City, '') = '' AND ISNULL(Preferred_Postal_Code, '') = '')
  OR (ISNULL(Preferred_Addrline1, '') = '' AND ISNULL(Preferred_Postal_Code, '') = '')
  OR (isnull(Preferred_Postal_Code,'') NOT LIKE '[A-Z][0-9][A-Z] [0-9][A-Z][0-9]' COLLATE LATIN1_GENERAL_BIN and isnull(Preferred_Country,'') like '')
  OR (W4.SeqNumber NOT IN (SELECT SeqNumber FROM Phase4_FinalWork.Working W INNER JOIN [_Master_].[dbo].[tblProvinces] P ON REPLACE(Preferred_ProvinceState,'(Qu bec)','QC') = ProvinceShort AND LEFT(W.Preferred_Postal_Code,1) = P.FirstCharacter AND LEN(ISNULL(Preferred_Country, ''))=0 AND Preferred_ProvinceState IS NOT NULL AND Preferred_Postal_Code IS NOT NULL))
  OR (W4.SeqNumber IN (SELECT SeqNumber FROM Phase4_FinalWork.Working WHERE Preferred_Addrline1='Homeless' OR Preferred_Addrline1='N/A' OR Preferred_Addrline1='Na' OR Preferred_Addrline1='Nfa' OR Preferred_Addrline1='NO Fixed Address' OR Preferred_Addrline1='Tbu' OR Preferred_Addrline1='To Be Updated' OR Preferred_Addrline1='Unknown' OR Preferred_Addrline1='Update' OR Preferred_Addrline1='None' OR Preferred_Addrline1='Anon' OR Preferred_Addrline1='Anonymous'))
)
 
/*
UPDATE W1 SET W1.CleansingStatus='Removed - Uncorrectable'
FROM Phase4_FinalWork.Working AS W4
INNER JOIN Phase1_Cleansing.Working AS W1 ON W4.SeqNumber=W1.SeqNumber
LEFT JOIN Phase2_AddressCorrection.tmpCorrectedData AS AC ON W4.SeqNumber=AC.SeqNumber
LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W4.SeqNumber=NC.SeqNumber
WHERE ISNULL(NC.Valid, ISNULL(AC.Valid, '')) NOT IN ('C', 'V')
AND LEN(ISNULL(W4.Preferred_Country, ''))=0
AND (
  ISNULL(W4.Preferred_Postal_Code,'') = ''
  OR (ISNULL(W4.Preferred_Addrline1, '') = '' AND SUBSTRING(W4.Preferred_Postal_Code, 2, 1)<>'0')
  OR (ISNULL(W4.Preferred_Addrline1, '') = '' AND ISNULL(W4.Preferred_City, '') = '')
  OR (ISNULL(W4.Preferred_City, '') = '' AND ISNULL(W4.Preferred_Postal_Code, '') = '')
  OR (ISNULL(W4.Preferred_Addrline1, '') = '' AND ISNULL(W4.Preferred_Postal_Code, '') = '')
  OR (isnull(W4.Preferred_Postal_Code,'') NOT LIKE '[A-Z][0-9][A-Z] [0-9][A-Z][0-9]' COLLATE LATIN1_GENERAL_BIN and isnull(W4.Preferred_Country,'') like '')
  OR (W4.SeqNumber NOT IN (SELECT SeqNumber FROM Phase4_FinalWork.Working W INNER JOIN [_Master_].[dbo].[tblProvinces] P ON REPLACE(Preferred_ProvinceState,'(Qu bec)','QC') = ProvinceShort AND LEFT(W.Preferred_Postal_Code,1) = P.FirstCharacter AND LEN(ISNULL(Preferred_Country, ''))=0 AND Preferred_ProvinceState IS NOT NULL AND Preferred_Postal_Code IS NOT NULL))
  OR (W4.SeqNumber IN (SELECT SeqNumber FROM Phase4_FinalWork.Working WHERE Preferred_Addrline1='Homeless' OR Preferred_Addrline1='N/A' OR Preferred_Addrline1='Na' OR Preferred_Addrline1='Nfa' OR Preferred_Addrline1='NO Fixed Address' OR Preferred_Addrline1='Tbu' OR Preferred_Addrline1='To Be Updated' OR Preferred_Addrline1='Unknown' OR Preferred_Addrline1='Update'))
)
 
DELETE FROM Phase4_FinalWork.Working
WHERE SeqNumber IN (
  SELECT SeqNumber 
  FROM Phase1_Cleansing.Working
  WHERE  CleansingStatus = 'Removed - Uncorrectable'
)
*/
 
-- Uncorrectable records - possibly not mailable, either correct manually or remove below - add SeqNumber exclusions to: "AND W1.SeqNumber NOT IN ('')"
SELECT W4.SeqNumber, W4.[Priority], W4.Segment, W4.Primary_Addressee, W4.VariableContent10, W4.Primary_Org_Name, W4.VariableContent9,
  W4.Preferred_Addrline1, W4.Preferred_Addrline2, W4.Preferred_Addrline3,  
  W4.Preferred_City, W4.Preferred_ProvinceState, W4.Preferred_Postal_Code, W4.Preferred_Country, 
  ISNULL(NC.Valid, ISNULL(AC.Valid, NULL)) AS Valid,
  ISNULL(NC.Correct, ISNULL(AC.Correct, NULL)) AS Correct,
  ISNULL(NC.Correct_Text, ISNULL(AC.Correct_Text, '')) AS Correct_Text
FROM Phase4_FinalWork.Working AS W4
LEFT JOIN Phase2_AddressCorrection.tmpCorrectedData AS AC ON W4.SeqNumber=AC.SeqNumber
LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W4.SeqNumber=NC.SeqNumber
WHERE ISNULL(NC.Valid, ISNULL(AC.Valid, ''))='U'
AND SUBSTRING(Preferred_Postal_Code, 2, 1)<>'0'
AND (
  (
    Preferred_Addrline1 NOT IN ('GD') 
    AND Preferred_Addrline1 LIKE '%[A-Z]%' 
    AND Preferred_Addrline1 NOT LIKE '%[0-9]%' 
    AND LEN(ISNULL(Preferred_Addrline2, ''))=0
  )
  OR (
    Preferred_Addrline1 NOT LIKE '%[A-Z]%' 
    AND Preferred_Addrline1 LIKE '%[0-9]%' 
    AND LEN(ISNULL(Preferred_Addrline2, ''))=0
  )
)
AND W4.SeqNumber NOT IN ('')
ORDER BY [Priority]
 
/*
UPDATE W1 SET W1.CleansingStatus='Removed - Uncorrectable'
FROM Phase1_Cleansing.Working AS W1
LEFT JOIN Phase2_AddressCorrection.tmpCorrectedData AS AC ON W1.SeqNumber=AC.SeqNumber
LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W1.SeqNumber=NC.SeqNumber
WHERE ISNULL(NC.Valid, ISNULL(AC.Valid, ''))='U'
AND SUBSTRING(Preferred_Postal_Code, 2, 1)<>'0'
AND (
  (
    Preferred_Addrline1 NOT IN ('GD') 
    AND Preferred_Addrline1 LIKE '%[A-Z]%' 
    AND Preferred_Addrline1 NOT LIKE '%[0-9]%' 
    AND LEN(ISNULL(Preferred_Addrline2, ''))=0
  )
  OR (
    Preferred_Addrline1 NOT LIKE '%[A-Z]%' 
    AND Preferred_Addrline1 LIKE '%[0-9]%' 
    AND LEN(ISNULL(Preferred_Addrline2, ''))=0
  )
)
AND W1.SeqNumber NOT IN ('')
 
DELETE FROM Phase4_FinalWork.Working
WHERE SeqNumber IN (
  SELECT SeqNumber 
  FROM Phase1_Cleansing.Working
  WHERE  CleansingStatus = 'Removed - Uncorrectable'
)
*/
 
-- Check Remaining Uncorrectable Addresses - Spot check records that obviously will not mail and remove manually
select * from (
SELECT W4.SeqNumber, W4.Preferred_Addrline1, W4.Preferred_Addrline2, W4.Preferred_Addrline3, W4.Preferred_Addrline4, W4.Preferred_Addrline5, 
  W4.Preferred_City, W4.Preferred_ProvinceState, W4.Preferred_Postal_Code, W4.Preferred_Country, 
  ISNULL(NC.Valid, ISNULL(AC.Valid, NULL)) AS Valid,
  ISNULL(NC.Correct, ISNULL(AC.Correct, NULL)) AS Correct,
  ISNULL(NC.Correct_Text, ISNULL(AC.Correct_Text, '')) AS Correct_Text
FROM Phase4_FinalWork.Working AS W4
LEFT JOIN Phase2_AddressCorrection.tmpCorrectedData AS AC ON W4.SeqNumber=AC.SeqNumber
LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W4.SeqNumber=NC.SeqNumber
WHERE ISNULL(NC.Valid, ISNULL(AC.Valid, '')) NOT IN ('C', 'V')
AND LEN(ISNULL(W4.Preferred_Country, ''))=0 ) X
order by dbo.GETWORDCOUNT(Correct_Text,',') desc, Correct_Text
 
 
-- RUN INTER/INTRA REPORT and SUPPRESSION DETAILS REPORT BEFORE REMOVING UNCORRECTABLES
-- Remove Uncorrectable (if necessary) - usually we will remove only non-donors - update condition accordingly
/*
UPDATE W1 SET W1.CleansingStatus='Removed - Uncorrectable' 
FROM Phase1_Cleansing.Working AS W1
WHERE W1.SeqNumber IN (
  SELECT W4.SeqNumber
  FROM Phase4_FinalWork.Working AS W4
  LEFT JOIN Phase2_AddressCorrection.tmpCorrectedData AS AC ON W4.SeqNumber=AC.SeqNumber
  LEFT JOIN Phase2_AddressCorrection.tmpNCOA_Data AS NC ON W4.SeqNumber=NC.SeqNumber
  WHERE ISNULL(NC.Valid, ISNULL(AC.Valid, '')) NOT IN ('C', 'V')
  AND SUBSTRING(W4.SeqNumber, 7, 1)<>'M'
  AND LEN(ISNULL(W4.Preferred_Country, ''))=0
)
 
DELETE FROM Phase4_FinalWork.Working 
WHERE SeqNumber IN (
  SELECT SeqNumber 
  FROM Phase1_Cleansing.Working
  WHERE  CleansingStatus = 'Removed - Uncorrectable'
)
*/
 
-- ACQUISITION ONLY:
-- Remove List DNM  
SELECT W1.SeqNumber
FROM Phase1_Cleansing.Working AS W1
INNER JOIN (
  select W4.SeqNumber
  from [Phase4_FinalWork].Working W4 join
    [Phase2_AddressCorrection].tmpDNM_Data C on W4.SeqNumber = C.SeqNumber
  where DNM_CODES = 'UC'
  AND SUBSTRING(W4.SeqNumber, 7, 1)='L'
) AS DNM ON W1.SeqNumber=DNM.SeqNumber
 
/*
UPDATE W1 SET W1.CleansingStatus= 'Removed - DNM'
FROM Phase1_Cleansing.Working AS W1
INNER JOIN (
  select W4.SeqNumber
  from [Phase4_FinalWork].Working W4 join
    [Phase2_AddressCorrection].tmpDNM_Data C on W4.SeqNumber = C.SeqNumber
  where DNM_CODES = 'UC'
  AND SUBSTRING(W4.SeqNumber, 7, 1)='L'
) AS DNM ON W1.SeqNumber=DNM.SeqNumber
 
DELETE W4 
FROM Phase4_FinalWork.Working AS W4
INNER JOIN (
  select W4.SeqNumber
  from [Phase4_FinalWork].Working W4 join
    [Phase2_AddressCorrection].tmpDNM_Data C on W4.SeqNumber = C.SeqNumber
  where DNM_CODES = 'UC'
  AND SUBSTRING(W4.SeqNumber, 7, 1)='L'
) AS DNM ON W4.SeqNumber=DNM.SeqNumber
*/
 
-- Check Custom fields to see if currency formating is required - REMOVE '$', '.00' from any secondary asks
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
  FROM P4W
)
SELECT DISTINCT [Lang], Preferred_Language, Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12 
FROM Phase4_FinalWork.Working AS W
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
 
--Check if currency formatting is required for any custom fields based on the query above:
SELECT  
SeqNumber,
Primary_Addressee,
Ask1,
Ask2,
Ask3,
Custom2,
replace(format(cast(REPLACE(REPLACE(REPLACE(Custom2,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00','') as [Custom2 English],
replace(replace(format(cast(REPLACE(REPLACE(REPLACE(Custom2,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''),',',' ') as [Custom2 French],
Custom3,
replace(format(cast(REPLACE(REPLACE(REPLACE(Custom3,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00','') as [Custom3 English],
replace(replace(format(cast(REPLACE(REPLACE(REPLACE(Custom3,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''),',',' ') as [Custom3 French],
Custom4,
replace(format(cast(REPLACE(REPLACE(REPLACE(Custom4,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00','') as [Custom4 English],
replace(replace(format(cast(REPLACE(REPLACE(REPLACE(Custom4,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''),',',' ') as [Custom4 French]
from Phase4_FinalWork.Working
 
--Currency Formatting for English (using comma (','))
/*
update Phase4_FinalWork.Working
set 
custom2 = replace(format(cast(REPLACE(REPLACE(REPLACE(Custom2,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''), 
custom3 = replace(format(cast(REPLACE(REPLACE(REPLACE(custom3,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''), 
custom4 = replace(format(cast(REPLACE(REPLACE(REPLACE(custom4,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00','')
where Left(Custom1,1) = 'E'
*/
 
--Currency Formatting for French (using splace (' '))
/*
update Phase4_FinalWork.Working
set 
custom2 = replace(replace(format(cast(REPLACE(REPLACE(REPLACE(Custom2,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''),',',' '), 
custom3 = replace(replace(format(cast(REPLACE(REPLACE(REPLACE(Custom3,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''),',',' '), 
custom4 = replace(replace(format(cast(REPLACE(REPLACE(REPLACE(Custom4,'$',''),',',''),' ','') as decimal(18,2)),'N','en-US'),'.00',''),',',' ') 
where Left(Custom1,1) = 'F'
*/
 
-- Check for any other formatting that might be required of the custom fields
SELECT DISTINCT Custom1, Custom2, Custom3, Custom4, Custom5, Custom6, Custom7, Custom8, Custom9, Custom10, Custom11, Custom12 
FROM Phase4_FinalWork.Working
 
-- Run: DEX - Data QC Script: -- ******* SECTION 3 - Address ******* --
 
 
-- Missed Dupe Sprocs:
 
-- Household Level (Acquisition): EXEC [dbo].[uspHouseholdDupeCheck] 1
-- Household Level: EXEC [dbo].[uspHouseholdDupeCheck]
 
-- EXEC [uspApplyMissedDupes] 'Household'
 
-- Spousal Level: EXEC [dbo].[uspSpousalDupeCheck]
-- Spousal Level (include initials): EXEC [dbo].[uspSpousalDupeCheck] 1
 
-- EXEC [uspApplyMissedDupes] 'Individual + Spousal'
 
-- Individual Level: EXEC [dbo].[uspIndividualDupeCheck]
-- Individual Level (include initials): EXEC [dbo].[uspIndividualDupeCheck] 1
 
-- EXEC [uspApplyMissedDupes] 'Individual'
 
-- Company Level: TODO
 
 
--Flag a dupe in phase3 and remove from phase4
declare @KeepID varchar(50) = ''
declare @removeID varchar(50) = ''
/*
update Phase3_MergePurge.Working set MergePurgeStatus ='Duplicate', MergePurgeReason = 'Duplicate record (Individual): '+ (select seqnumber from Phase4_FinalWork.Working where primary_id = @KeepID) where primary_id = @removeID
delete from Phase4_FinalWork.Working where primary_id = @removeID
*/
 
 
 
-- CUT strategy code
 
DECLARE @BudgetRows INT = 18500
DECLARE @Priority INT = #
DECLARE @PackageVersion varchar(10) = ''
 
DECLARE @TotalRows INT = (select count(*) from Phase4_FinalWork.Working WHERE Docket = '#')
DECLARE @TotalInPriority INT = (select count(*) from Phase4_FinalWork.Working where Priority = @Priority)
DECLARE @RemoveAmount INT = @TotalRows - @BudgetRows
 
SELECT @TotalRows as TotalRows, @BudgetRows as BudgetRows, @TotalInPriority as TotalInPriority, @RemoveAmount as RemoveAmount
 
SELECT 
W1.SeqNumber, LastGiftAmount FROM Phase4_FinalWork.Working W1
INNER JOIN(SELECT ROW_NUMBER() OVER(ORDER BY LastGiftAmount ASC) AS Row, SeqNumber FROM Phase4_FinalWork.Working
where Priority = @Priority AND PackageVersion = @PackageVersion) W2 on W1.SeqNumber = W2.SeqNumber AND W2.Row <= @RemoveAmount
 
/*
UPDATE Phase3_MergePurge.Working
SET MergePurgeStatus = 'Cut' 
WHERE SeqNumber IN (
SELECT 
W1.SeqNumber FROM Phase4_FinalWork.Working W1
INNER JOIN(SELECT ROW_NUMBER() OVER(ORDER BY LastGiftAmount ASC) AS Row, SeqNumber FROM Phase4_FinalWork.Working
where Priority = @Priority AND PackageVersion = @PackageVersion) W2 on W1.SeqNumber = W2.SeqNumber AND W2.Row <= @RemoveAmount)
 
DELETE FROM Phase4_FinalWork.Working
WHERE SeqNumber IN (
SELECT 
SeqNumber 
FROM Phase3_MergePurge.Working
WHERE MergePurgeStatus = 'Cut' )
*/
 
 
-- Apply a last minute Kill File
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
