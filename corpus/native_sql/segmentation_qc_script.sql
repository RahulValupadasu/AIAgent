USE [16220F - FBW Year End]
return
--IPR QC
 
--xOutput - Counts by Package
BEGIN
  DECLARE @cols varchar(max)
  ;WITH CTE AS (SELECT DISTINCT PackageVersion FROM EXPORT)
  select @cols = STRING_AGG(quotename(isnull(packageversion,'Missing')),',') WITHIN Group (order by cast(replace(packageversion, 'P', '') as int) asc)  FROM CTE
  Declare @sqlQuery nvarchar(max) 
  set @sqlQuery =
  N'select Docket,Priority,Segment,AppealCode,PackageCode,' + replace(@cols, ',', ' + ') + ' as [Total],'+@cols+' FROM (
  select E.Docket,E.Primary_ID,S.Priority, S.Segment, E.AppealCode, E.PackageCode,E.PackageVersion
  FROM tblSegments S
  Left Join Export E
  on S.priority = E.priority )AS TABLE1
  PIVOT (count(Primary_ID) FOR PackageVersion in ('+@cols+')) AS TABLE2
  ORDER by Priority'
  exec (@sqlQuery)
END
  GO
--xOutput - Counts by Package (with Data Panel)
BEGIN
  DECLARE @cols varchar(max)
  ;WITH CTE AS (SELECT DISTINCT PackageVersion, DataPanel, isnull(PackageVersion, 'Unknown') + ' : ' + isnull(DataPanel, 'Unknown') as Combined FROM EXPORT)
  select 
    @cols = STRING_AGG(quotename(isnull(Combined,'Missing')),',') WITHIN Group (order by cast(replace(packageversion, 'P', '') as int), DataPanel asc)  
  FROM CTE
 
  Declare @sqlQuery nvarchar(max) 
  set @sqlQuery =
  N'select *, ' + replace(@cols, ',', ' + ') + ' as [Total] FROM (
  select E.Primary_ID,S.Priority, S.Segment, E.AppealCode, E.PackageCode, isnull(E.PackageVersion, ''Unknown'') + '' : '' + isnull(E.DataPanel, ''Unknown'') as Combined
  FROM tblSegments S
  Left Join Export E
  on S.priority = E.priority )AS TABLE1
  PIVOT (count(Primary_ID) FOR Combined in ('+@cols+')) AS TABLE2
  ORDER by Priority, AppealCode'
  exec (@sqlQuery)
END
  GO
--xQC Segmentation
BEGIN
  DECLARE @cols varchar(max)
  WITH CTE AS (SELECT DISTINCT PackageVersion FROM EXPORT)
  select @cols = STRING_AGG(quotename(isnull(packageversion,'Missing')),',') WITHIN Group (order by cast(replace(packageversion, 'P', '') as int) asc)  FROM CTE
  Declare @sqlQuery nvarchar(max) 
  set @sqlQuery =
  N'select *, ' + replace(@cols, ',', ' + ') + ' as [Total] FROM (
  select Docket,Priority,Segment,DonationMatrix,ParagraphCode1,DataPanel,AppealCode,PackageCode,FundCode,PackageVersion,
  (SELECT COUNT(N.SampleRecord) 
  from Export N
  where SampleRecord = 1 
  AND N.Segment=E.Segment 
  AND N.DonationMatrix=E.DonationMatrix 
  AND E.PackageCode=N.PackageCode 
  AND E.DataPanel=N.DataPanel
  AND E.ParagraphCode1=N.ParagraphCode1
  AND E.PackageVersion=N.PackageVersion
  ) as [Sample Records Selected]
  FROM Export E
  )AS TABLE1
  PIVOT (count(Docket) FOR PackageVersion in ('+@cols+')) AS TABLE2
  ORDER by Priority, ParagraphCode1, [DonationMatrix], DataPanel
  '
  exec (@sqlQuery)
END
  GO
--xOutput Totals Count
BEGIN
  DECLARE @cols varchar(max)
  WITH CTE AS (SELECT DISTINCT PackageVersion FROM EXPORT)
  select @cols = STRING_AGG(quotename(isnull(packageversion,'Missing')),',') WITHIN Group (order by cast(replace(packageversion, 'P', '') as int) asc) FROM CTE
  Declare @sqlQuery nvarchar(max) 
  set @sqlQuery =
  N'
  select *, ' + replace(@cols, ',', ' + ') + ' as [Total] from
  (select PackageVersion 
  FROM Export) q1
  PIVOT (count(PackageVersion) FOR PackageVersion in ('+@cols+')) q2'
  exec (@sqlQuery)
END
  GO
--xQC - Grid Calculations
BEGIN
  Select * from vwQCGridCalculations
  select * from export where ask1 > 1000 --lastgiftamount > 1000 and donationmatrix like '%upgrade%'
END
  GO
--xQC - Grid Check (LG)
BEGIN
  Select * from FBW.vwQCGridCheckLG order by DonationMatrix, MinLG, Ask1, Ask2, Ask3
END
  GO
--xQC - Duplicates in Export
BEGIN
  select * from vwQCDuplicatesinExport ORDER BY Primary_ID
END
  GO
--xQC - Grid Repeat Values
BEGIN
  select * from vwQCGridRepeatValues ORDER BY Priority
END
  GO
--xQC - Check Phone & Email
BEGIN
  select * from vwQCCheckPhoneEmail
END
  GO
--xQC - Meals / Tangibility 
BEGIN
  SELECT DISTINCT Ask1, Ask2, Ask3, Ask4, Custom9, Custom10, Custom11
  FROM EXPORT 
  WHERE ask1 is not null
  ORDER BY ASK1, ASK2, ASK3
END
  GO
 
BEGIN
  select * from [dbo].[YEDM-26 Cash Only] where CnAdrPrf_Addrline1  LIKE '%' + CHAR(10) + '%'
     OR CnAdrPrf_Addrline1 LIKE '%' + CHAR(13) + '%';
 
  SELECT 
    CnAdrPrf_Addrline1,
    CHARINDEX(CHAR(10), CnAdrPrf_Addrline1) AS NewlinePosition
  FROM [dbo].[YEDM-26 Cash Only]
  WHERE CnAdrPrf_Addrline1 LIKE '%' + CHAR(10) + '%';
 
  SELECT CnAdrSal_Addressee
  FROM [dbo].[YEDM-26 Cash Only]
  WHERE CnAdrSal_Salutation LIKE '%,' + CHAR(13) + '%';
END
 
--1. Check file counts
exec [_Master_].dbo.spoFileCounts '\\beas07\Storage\Clients\The FoodBank of Waterloo Region\2026\16220F - Year End\Segmentation\Incoming Files' --Moved function to _master_
exec [dbo].[spoTableCounts] 'YEDM%'
exec [dbo].[spoTableCounts] '%match%'
select count(1) from Names
 
--1.a. Killfiles check if applied
select 
  [File], 
  count(1) as Qty
from Suppressions
group by [File]
order by Qty desc
 
-- 1.b Check suppressions
select 
  Reason,
  Notes,
  count(1) as Qty
from Suppressed
group by Reason, Notes
order by Qty desc
 
-- 1.c Compare against previous job
SELECT E.Priority, E.Segment, P4W.Priority, P4W.Segment, count(1) 
FROM Export E FULL OUTER JOIN
[BEAS07\EXECUTION].[16216F - FBW Holiday Donor].[Phase4_FinalWork].Working P4W ON E.Primary_ID = P4W.Primary_ID
GROUP BY E.Priority, E.Segment, P4W.Priority, P4W.Segment
ORDER BY E.Priority, E.Segment, P4W.Priority, P4W.Segment
 
select 'Export', count(1) from Export
select '16216 Export', count(1) from [16216F - FBW Holiday Donor].dbo.Export
select '16216 P4W', count(1) from [BEAS07\EXECUTION].[16216F - FBW Holiday Donor].[Phase4_FinalWork].Working P4W

-- 2
select curseg.segment as 'Current',prevseg.Segment as 'Previous', '||' AS '||',e.priority as 'CURRENT PRIORITY', isnull(e.segment,'---------segment excluded---------') as 'CURRENT SEGMENT',e.c1 as 'CURRENT EXPORT count', curseg.ExSeg  as 'CURRENT SEGMENTED count', sup.suppcount as 'Supressed',   '-->' as ' -->', x.priority as 'PREV PRIORITY', isnull(x.segment,'---------segment excluded---------') as 'PREV SEGMENT','###' as ' ###', x.c2 as 'PREV EXPORT count', prevseg.PREVSeg as 'PREV SEGMENTED count', e.c1-x.c2 as 'CUR vs PREV',
case when (e.c1-x.c2) < 0 then 'DOWN' when (e.c1-x.c2) > 0 then 'UP' end as 'INC or DEC' , case when (e.c1-x.c2) > 250 then 'High Variance' when (e.c1-x.c2) < -250 then 'High Variance' end as 'Variance Flag'
from (
  select priority, segment, count(1) c1 from export
  group by priority, segment) e
full join 
  (select priority, segment, count(1) c2 from [16216F - FBW Holiday Donor]..Export
  group by priority, segment) x 
  on e.priority = x.priority
full join (
  select segment, count(1) as ExSeg from Segmented
  group by segment) curseg
  on e.priority = curseg.segment OR x.priority = curseg.segment
full join (
  select segment, count(1) as PREVSeg from [16216F - FBW Holiday Donor]..Segmented
  group by segment) prevseg
  on curseg.Segment = prevseg.segment OR x.priority = prevseg.segment
full join (
  select segment, count(1) as suppcount from Segmented where cnbio_id in (
  select primary_id from Suppressed)
  group by segment
  ) sup on e.Priority = sup.Segment
order by e.priority, x.priority,curseg.segment,prevseg.Segment,e.segment, x.segment asc
 
 
-- 3. Check foreign characters
-- Checking Primary, Preferred & Varcont fields ONLY
BEGIN
  drop table IF EXISTS #tmpColumns
  select distinct C.Name 
  into #tmpColumns
  from sys.columns C join 
    sys.tables T on C.object_id = T.object_id 
  where T.Name = 'Export' and
    (C.Name like 'Primary%' OR (C.Name like 'Preferred%' AND C.Name not like '%phone%' OR C.Name like 'VariableContent%'))
 
  DECLARE @CharMatch nvarchar(50) = 'A-Za-z0-9. &(),:+'''' #/"@_-'
  DECLARE @SeparatorClause nvarchar(100) = '] LIKE ''%[^' + @CharMatch + ']%'' OR ['
 
  DECLARE @sql nvarchar(max) = 'SELECT Primary_ID, patindex(Primary_ID [' + (select string_agg(Name, '], [') from #tmpColumns) + '] FROM Export WHERE ([' +
    (select string_agg(Name, @SeparatorClause) FROM #tmpColumns) + 
    replace(@SeparatorClause, ' OR [', '') + ')'
  -- PRINT @sql
  exec sp_sqlexec @sql
END
 
 
-- 4. Check that no segments have 0 records
select S.Priority, S.Segment, 0 as Qty 
from tblSegments S left join Export E on S.Priority = E.Priority where E.Priority is null
order by S.Priority
 
-- 5. Check variable content:
-- 5a. Email related
select 
  case 
    when Preferred_Email1 is null then 'No Email'
    when Preferred_Email1 = isnull(VariableContent4, '') then 'Email = VarCont4'
    else 'Other'
  end as Status,
  ParagraphCode2,
  count(1) as Qty
from Export
group by 
  case 
    when Preferred_Email1 is null then 'No Email'
    when Preferred_Email1 = isnull(VariableContent4, '') then 'Email = VarCont4'
    else 'Other'
  end,
  ParagraphCode2
 
-- 5b. Custom5 = Year
select 
  Custom5, min([LastGiftDate]) as MinLGDate, max([LastGiftDate]) as MaxLGDate, count(1) as Qty
from Export
group by
  Custom5
order by
  Custom5
 
-- 6. Grid assignment --Not applicable
--select distinct DonationMatrix, 
--  DataPanel, 
--  case when Year(isnull(LastGiftDate, '1900-01-01')) = 2026 then 1 else 0 end as [LG in 2026], 
--  count(1) Qty 
--from Export
--group by DonationMatrix, 
--  DataPanel, 
--  case when Year(isnull(LastGiftDate, '1900-01-01')) = 2026 then 1 else 0 end
--order by  DonationMatrix, 
--  DataPanel, 
--  case when Year(isnull(LastGiftDate, '1900-01-01')) = 2026 then 1 else 0 end
 
-- 6a. Check monthly grids
select distinct
  Priority, Segment, datapanel, ParagraphCode1, MonthlyAsk1, MonthlyAsk2, MonthlyAsk3
from Export
 
-- 7. Missing / invalid addresses
select * from Export where Preferred_Addrline1 is null
 
-- 8. 5K+
select * from Export E where LastGiftAmount >= 10000
 
-- 9. Under $10
select * from Export where LastGiftAmount < 10
 
-- 10. <Custom2> = Last Monthly Gift Amount --Not applicable
--select distinct LastGiftAmount, Custom2, o.[Last Recurring Gift Amount]
--from Export E
--full join [dbo].[Monthly donors with last gift date match file for Blakely] O
--  on E.primary_id = O.[Constituent ID] 
--where Custom2 is not null
 
-- 10a. Checking appeal of last gift amount for monthly --Not applicable
--select
--  case when N.CnLGf_1_Apls_1_01_Ap_Appeal_ID = 'Monthly' then 1 else 0 end as Monthly, Datapanel, count(1)
--from Export E inner join 
--  Names N on E.Primary_ID = N.CnBio_ID
--where E.Priority = 4
--group by
--  case when N.CnLGf_1_Apls_1_01_Ap_Appeal_ID = 'Monthly' then 1 else 0 end, Datapanel
--order by
--  case when N.CnLGf_1_Apls_1_01_Ap_Appeal_ID = 'Monthly' then 1 else 0 end, DataPanel
 
-- check for records with asks for "soft ask"
select priority,segment,primary_id,DonationMatrix,ask1,ask2,ask3
from Export
where DonationMatrix='Soft Ask' and ask1 is not null
 
-- check data panels vs 16212
SELECT E.Primary_ID, E.DataPanel, P4W.DataPanel as PrevDataPanel
into #tmpDataPanelComparison
FROM Export E LEFT JOIN
[BEAS07\EXECUTION].[16216F - FBW Holiday Donor].[Phase4_FinalWork].Working P4W ON E.Primary_ID = P4W.Primary_ID
 
select * 
from #tmpDataPanelComparison 
where DataPanel in ('C', 'D') and PrevDataPanel is null
 
 
-- Final counts
select * from PackageCounts order by Priority
select count(1) from Export
select * from suppressed
select top 100 * from export
select * from .vwCvrVariables
select * from .vwCvrAsksCheck
 
select  segment, ParagraphCode1, v.[F2] from export e inner join [dbo].[16220 FBW 26 Year End DM Data Plan v3 New Variables - Variable Strategy] v on e.ParagraphCode1 = v.[F1]
group by  ParagraphCode1, segment,v.[F2]
 
select ask1, ask2, ask3, '->' as '4X amounts ->', custom6 as 'CUSTOM6  (ask1x4)', custom7 as 'CUSTOM7 (ask2x4)' ,custom8 as 'CUSTOM8 (ask3x4)' ,'->' as '2X amounts ->',custom9 as 'CUSTOM9 (ask1x2)', custom10 as 'CUSTOM10 (ask2x2)', custom11 as 'CUSTOM11 (ask3x2)'
from export
 
select distinct priority, segment,PackageVersion, DataPanel,packagecode  from export where Priority in (15,16,17)
