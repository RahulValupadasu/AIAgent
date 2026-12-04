USE [99998F - FBW Training - RV]GO/****** Object:  StoredProcedure [dbo].[FinalCounts]    Script Date: 12/4/2026 2:50:26 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGOALTER PROCEDURE [dbo].[FinalCounts](    @SourceTable nvarchar(255) = 'Export',    @PackagesOnly INT = 0,    @SQLWhere nvarchar(max) = '1 = 1')ASBEGINDECLARE


        @insertQuery as nvarchar(max),        @cols AS NVARCHAR(MAX),        @selectcols AS NVARCHAR(MAX),        @query  AS NVARCHAR(MAX),        @queryTotal AS NVARCHAR(MAX)IF OBJECT_ID('tempdb.dbo.#GroupSegments', 'U') IS NOT NULLBEGINDROP TABLE #GroupSegments


    ENDIF OBJECT_ID('tempdb.dbo.#SortedGroupSegments', 'U') IS NOT NULLBEGINDROP TABLE #SortedGroupSegments


    ENDCREATE TABLE #GroupSegments    ([Priority] int, [Segment] varchar(100), [ColumnName] varchar(13), [Value] INT, Docket varchar(100), PackageVersion varchar(100))CREATE TABLE #SortedGroupSegments    (Docket varchar(100), PackageVersion INT)IF @PackagesOnly = 1BEGINSET @insertQuery = '        INSERT INTO #GroupSegments    SELECT      GM.Priority,     GM.Segment,      GM.Docket + '' : '' + GM.PackageVersion,     QTY,    GM.Docket,    GM.PackageVersion    FROM ' + @SourceTable + ' GM LEFT JOIN      (SELECT Priority, Segment, Docket + '' : '' + PackageVersion as DockPack, COUNT(1) AS QTY  FROM Export    GROUP BY Priority, Segment, Docket + '' : '' + PackageVersion) W ON W.Priority = GM.Priority AND W.DockPack = GM.Docket + '' : '' + GM.PackageVersion AND W.Segment=GM.Segment    where ' + @SQLWhere + '    GROUP BY    GM.Priority,    GM.Segment,     GM.Docket + '' : '' + GM.PackageVersion,    QTY,    GM.Docket,    GM.PackageVersion    'exec sp_executesql @insertQuery




    INSERT INTO #SortedGroupSegments


    SELECT Docket,try_cast(replace(PackageVersion,'P','') as int) as PackageVersion from (SELECT Docket,PackageVersion


    From #GroupSegments


    group by Docket,PackageVersion   


    ) X


    order by Docket asc, PackageVersion ascselect @cols = STUFF((SELECT ',' + QUOTENAME(Docket+' : P'+cast(PackageVersion as varchar(max)) )from #SortedGroupSegments


                        ORDER BY Docket asc,PackageVersion ASCFOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')select @selectcols = STUFF((SELECT ',' + QUOTENAME(Docket+' : P'+cast(PackageVersion as varchar(max))) + ' = isnull(' + QUOTENAME(Docket+' : P'+cast(PackageVersion as varchar(max)))  + ',0)'from #SortedGroupSegments


                        ORDER BY Docket asc,PackageVersion ASCFOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')set @query = N'SELECT Priority, Segment, ' + @selectcols + N' from                  (                    select Priority, Segment, value, ColumnName                    from #GroupSegments                ) x                pivot                 (                   SUM(value)                    for ColumnName in (' + @cols + N')                ) p                 Order by Priority'set @queryTotal = N'SELECT Priority, Segment, ' + @selectcols + N' from                  (                    select '''' as Priority, ''Total'' as Segment, value, ColumnName                    from #GroupSegments                ) x                pivot                 (                   SUM(value)                    for ColumnName in (' + @cols + N')                ) p                 Order by Priority 'ENDELSEBEGINALTER TABLE #GroupSegments ADD Datapanel Varchar(100)ALTER TABLE #SortedGroupSegments ADD Datapanel Varchar(100)SET @insertQuery = '        INSERT INTO #GroupSegments    SELECT     GM.Priority,     GM.Segment,    GM.Docket + '' : '' + GM.PackageVersion + GM.DataPanel,    QTY,    GM.Docket,    GM.PackageVersion,    GM.DataPanel    FROM ' + @SourceTable + ' GM LEFT JOIN      (SELECT Priority, Segment, Docket + '' : '' + PackageVersion + DataPanel as DockPack, COUNT(1) AS QTY  FROM Export    GROUP BY Priority, Segment, Docket + '' : '' + PackageVersion + DataPanel) W ON W.Priority = GM.Priority AND W.DockPack = GM.Docket + '' : '' + GM.PackageVersion + GM.DataPanel AND W.Segment=GM.Segment    GROUP BY    GM.Docket,GM.PackageVersion,GM.DataPanel,    GM.Priority,    GM.Segment,     GM.Docket + '' : '' + GM.PackageVersion + GM.DataPanel,    QTY,    GM.Docket,    GM.PackageVersion,    GM.DataPanel    'exec sp_executesql @insertQuery




    INSERT INTO #SortedGroupSegments


    SELECT Docket,try_cast(replace(PackageVersion,'P','') as int) as PackageVersion ,Datapanel  from (SELECT Docket,PackageVersion,Datapanel


    From #GroupSegments


    group by Docket,PackageVersion,Datapanel   


    ) X


    order by PackageVersion,Datapanel ascselect @cols = STUFF((SELECT ',' + QUOTENAME(cast(Docket as Varchar(max))+' : P'+cast(PackageVersion as varchar(max))+DataPanel )from #SortedGroupSegments


                        group by Docket,PackageVersion,DataPanel


                        ORDER BY Docket asc,PackageVersion asc,Datapanel ASCFOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')select @selectcols = STUFF((SELECT ',' + QUOTENAME(cast(Docket as Varchar(max))+' : P'+cast(PackageVersion as varchar(max))+DataPanel ) + ' = isnull(' +QUOTENAME(cast(Docket as Varchar(max))+' : P'+cast(PackageVersion as varchar(max))+DataPanel ) + ',0)'from #SortedGroupSegments


                        group by Docket ,PackageVersion ,Datapanel


                        ORDER BY Docket asc,PackageVersion asc,Datapanel ascFOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')set @query = N'SELECT Priority, Segment, ' + @selectcols + N' from                  (                    select Priority, Segment, value, ColumnName                    from #GroupSegments                ) x                pivot                 (                   SUM(value)                    for ColumnName in (' + @cols + N')                ) p                 Order by Priority'set @queryTotal = N'SELECT Priority, Segment, ' + @selectcols + N' from                  (                    select '''' as Priority, ''Total'' as Segment, value, ColumnName                    from #GroupSegments                ) x                pivot                 (                   SUM(value)                    for ColumnName in (' + @cols + N')                ) p                 Order by Priority 'ENDexec sp_executesql @query


    --exec sp_executesql @queryTotalEND
