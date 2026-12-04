ALTER Procedure [dbo]. [uspGross Counts] as
BEGIN
; WITH CTE AS (SELECT DISTINCT PackageVersion FROM EXPORT)
select @cols = STRING_AGG(quotename (isnull(packageversion, 'Missing')),',') WITHIN Group (order by cast(
Declare @sqlQuery nvarchar(max)
SET NOCOUNT ON
DECLARE @cols varchar(max)
select E. Unique ID, E. Priority, E. Segment, E.AppealCode, E. PackageCode, E. PackageVersion FROM Export E
inner Join tblSegments S
on S. priority= E. priority) AS TABLE1
PIVOT (count (Unique ID) FOR PackageVersion in ('+@cols+')) AS TABLE2
ORDER by Priority'
SET NOCOUNT OFF
exec (@sqlQuery)
END
