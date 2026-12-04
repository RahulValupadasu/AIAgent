USE [99998F - FBW Training - RV]GO/****** Object:  StoredProcedure [dbo].[CreatePackageCounts]    Script Date: 12/4/2026 2:49:07 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGOALTER PROCEDURE [dbo].[CreatePackageCounts]ASBEGINSET NOCOUNT ON;EXEC [_MASTER_]..uspRaiseMessage 'Running Package Counts Creation';DROP TABLE IF EXISTS #tmpNetCountsPackages;DROP TABLE IF EXISTS #Meta;DROP TABLE IF EXISTS PackageCounts;DROP TABLE IF EXISTS PackageCountsByAsk;-------------------------------------------------------------- Build PackageVersion → Pivot Columns------------------------------------------------------------SELECTCAST(REPLACE(PackageVersion,'P','') AS INT) AS [Order],        PackageVersion,        Datapanel,        Docket


    INTO #tmpNetCountsPackages


    FROM Export


    GROUP BY Docket,PackageVersion, Datapanel;DECLARE


        @PivotColumnsHeader NVARCHAR(MAX) = '',        @PivotColumnsSums   NVARCHAR(MAX) = '',        @PivotColumns       NVARCHAR(MAX) = '',        @QueryCountsBased   NVARCHAR(MAX);;WITH PV AS (SELECT DISTINCT Docket,[Order], Datapanel


        FROM #tmpNetCountsPackages


    )SELECT


        @PivotColumnsHeader = STRING_AGG('ISNULL(CAST(NULLIF(' + QUOTENAME(Docket+' P' + CAST([Order] AS VARCHAR) + ':' + Datapanel) + ',0) AS VARCHAR),'''') AS '+ QUOTENAME(Docket+' P' + CAST([Order] AS VARCHAR) + ':' + Datapanel),',') WITHIN GROUP (ORDER BY [Order]),        


        @PivotColumnsSums = STRING_AGG('SUM(CAST(NULLIF(' + QUOTENAME(Docket+' P' + CAST([Order] AS VARCHAR) + ':' + Datapanel) + ',0) AS INT)) AS '+ QUOTENAME(Docket+' P' + CAST([Order] AS VARCHAR) + ':' + Datapanel),',') WITHIN GROUP (ORDER BY [Order]),


        @PivotColumns = STRING_AGG(QUOTENAME(Docket+' P' + CAST([Order] AS VARCHAR) + ':' + Datapanel),',') WITHIN GROUP (ORDER BY [Order])FROM PV;-------------------------------------------------------------- Dynamic SQL: PackageCounts Pivot------------------------------------------------------------SET @QueryCountsBased = N'        SELECT            Priority,            Segment,            AppealCode,            PackageCode,            ' + @PivotColumnsHeader + ',            (                SELECT COUNT(1)                FROM Export e                WHERE ISNULL(e.PackageCode,CHAR(88)) = ISNULL(Q2.PackageCode,CHAR(88))                  AND ISNULL(e.AppealCode,CHAR(88))  = ISNULL(Q2.AppealCode,CHAR(88))                  AND e.Priority    = Q2.Priority                  AND e.Segment     = Q2.Segment                  AND e.Docket     = Q2.Docket            ) AS Total        INTO PackageCounts        FROM (            SELECT Docket, Priority, Segment, AppealCode, PackageCode,                   Docket+'' ''+PackageVersion + '':'' + Datapanel AS PackageVersion            FROM Export        ) Q1        PIVOT (            COUNT(PackageVersion)            FOR PackageVersion IN (' + @PivotColumns + ')        ) Q2        GROUP BY Docket,Priority, Segment, AppealCode, PackageCode, ' + @PivotColumns + '        ORDER BY Priority, Segment;    ';EXEC sys.sp_executesql @QueryCountsBased;PRINT 'SELECT * FROM PackageCounts ORDER BY Priority';SELECT * FROM PackageCounts ORDER BY Priority;-------------------------------------------------------------- Build DonationMatrix → Dynamic Ask Pivot Columns------------------------------------------------------------;WITH DM AS (SELECT DISTINCT DonationMatrix


        FROM Export


        WHERE DonationMatrix IS NOT NULL),    ColList AS (SELECT STRING_AGG(QUOTENAME(DonationMatrix), ',') AS Cols


        FROM DM


    ),    ColListIsNull AS (SELECT STRING_AGG('ISNULL(' + QUOTENAME(DonationMatrix) + ',0)', ' + ') AS ColsWrapped


        FROM DM


    )SELECT *INTO #Meta


    FROM ColList CROSS JOIN ColListIsNull;DECLARE


        @cols       NVARCHAR(MAX) = (SELECT Cols FROM #Meta),        @colsIsNull NVARCHAR(MAX) = (SELECT ColsWrapped FROM #Meta);DROP TABLE #Meta;-------------------------------------------------------------- Dynamic SQL: Ask-Based Pivot------------------------------------------------------------DECLARE @QueryAskBased NVARCHAR(MAX) = N'        SELECT            Docket,            Priority,            Segment,            ' + @cols + ',            ' + @colsIsNull + ' AS [Total]        INTO PackageCountsByAsk        FROM (            SELECT                 s.Docket,                s.Priority,                s.Segment,                e.DonationMatrix AS ExportGrid,                COUNT(e.UniqueID) AS ExportTotal            FROM tblSegments s            FULL OUTER JOIN Export e                ON s.Priority = e.Priority            GROUP BY s.Docket, s.Priority, s.Segment, e.DonationMatrix        ) Q        PIVOT (            SUM(ExportTotal)            FOR ExportGrid IN (' + @cols + ')        ) Pvt        ORDER BY Priority, Segment;    ';EXEC sys.sp_executesql @QueryAskBased;PRINT 'SELECT * FROM PackageCountsByAsk ORDER BY Priority';SELECT * FROM PackageCountsByAsk ORDER BY Priority;END;
