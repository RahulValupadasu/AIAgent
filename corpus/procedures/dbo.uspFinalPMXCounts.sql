USE [99998F - FBW Training - RV]GO/****** Object:  StoredProcedure [dbo].[uspFinalPMXCounts]    Script Date: 12/4/2026 2:39:40 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGOALTER procedure [dbo].[uspFinalPMXCounts] ASBEGINDeclare @Columns NVARCHAR(MAX)Declare @sql NVARCHAR(MAX)DROP TABLE IF EXISTS #PacksSELECT * INTO #Packs FROM (SELECT DOCKET,CAST(REPLACE(PACKAGEVERSION,'P','') AS INT) AS [PackageVersion],Count(1) as [qty]


  FROM Export


  GROUP BY DOCKET,CAST(REPLACE(PACKAGEVERSION,'P','') AS INT)) X


select @Columns = STRING_AGG(QUOTENAME([PackageVersion]),',') FROM (select distinct PackageVersion from #Packs) X


set @sql = 'select Docket,'+@columns+'FROM #PacksPIVOT (sum(qty) FOR PackageVersion in ('+@columns+')) X; select count(1) as [Total Qty] from Export'EXEC sp_executesql @sql;END
