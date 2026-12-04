ALTER PROCEDURE [dbo].[Splitfield]
@FieldValue varchar(max),
@Justification varchar(1)= null
AS
BEGIN
SET NOCOUNT ON
DROP TABLE IF EXISTS tempSplitTable
Create Table tempSplitTable (Portion varchar(max), Split varchar(Max))
select [value], Ron Number() over (order by (select 0)) as RN into #tempSplitvalue from string.split(@FieldValue, '/')
declare @Count int
IF (@Justification = 'L')
SET @Count = (SELECT CEILING (COUNT (1)/2.0) from string.split(@FieldValue, '/'))
SET @Count = (SELECT FLOOR (COUNT (1)/2.0) from string.split(@FieldValue, '/'))
declare @ECol varchar(max)
select @ECol = COALESCE(@ECol+'/','') + [value] from #tempSplitvalue where RN < @Count or (@Count in (0,1) AND (Select MAX(RN) from #tempSplitValue) = 1)
select @FCol COALESCE (@FCol+'/',)+ [value] from #tempSplitValue where RN @Count or (@Count in (0,1) AND (Select MAX(RN) from #tempSplitvalue) = 1)
DROP TABLE IF EXISTS #tempSplitValue
END
