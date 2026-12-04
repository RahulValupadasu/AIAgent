USE [99998F - FBW Training - RV]GO/****** Object:  StoredProcedure [dbo].[SplitPackage]    Script Date: 12/4/2026 2:46:41 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGO-- =============================================-- Author:    Anton Hofman-- Create date: July 25, 2023-- Description:  Package Splitting port from VBA/SQL for UNHCR Segmentation-- =============================================ALTER PROCEDURE [dbo].[SplitPackage]


@MINPRIORITY int,@MAXPRIORITY int,@PERCENT Decimal(3,3)ASBEGINSET NOCOUNT ONEXEC [_Master_]..uspRaiseMessage 'Running Package Splitting'DECLARE @PRIORITY INTDECLARE @PACKAGEVERSION VARCHAR(MAX)DECLARE @DATAPANEL VARCHAR(MAX)DECLARE @APPEALCODE VARCHAR(MAX)DECLARE @SELECTCOUNT INTDECLARE PACKAGESPLIT CURSORFORselect distinct priority,PackageVersion,Datapanel,Appealcode from Export where Datapanel like '%/%' AND PRIORITY BETWEEN @MINPRIORITY AND @MAXPRIORITY order by PRIORITYOPEN PACKAGESPLIT


  FETCH NEXT FROM PACKAGESPLIT INTO @PRIORITY,@PACKAGEVERSION,@DATAPANEL,@APPEALCODE


  WHILE @@FETCH_STATUS = 0  


  BEGINSelect @SELECTCOUNT = (SELECT CEILING(count(1)*@PERCENT) from Export wherePriority = @PRIORITY and


    packageversion = @PACKAGEVERSION and    Datapanel = @DATAPANEL)exec SplitField @PACKAGEVERSION




    declare @LPackage varchar(max)SET @LPackage = (SELECT TOP 1 Split FROM tempSplitTable WHERE PORTION = 'Left')declare @RPackage varchar(max)SET @RPackage = (SELECT TOP 1 Split FROM tempSplitTable WHERE PORTION = 'right')exec SplitField @DATAPANEL




    declare @LDatapanel varchar(max)SET @LDatapanel = (SELECT TOP 1 Split FROM tempSplitTable WHERE PORTION = 'Left')declare @RDatapanel varchar(max)SET @RDatapanel = (SELECT TOP 1 Split FROM tempSplitTable WHERE PORTION = 'right')UPDATE EXPORT SET


    PACKAGEVERSION = @LPackage,    DATAPANEL = @LDatapanel


    WHERE UniqueID IN (SELECT TOP (@SELECTCOUNT) UniqueID FROM EXPORT WHEREPriority = @PRIORITY AND


    packageversion = @PACKAGEVERSION AND    DATAPANEL = @DATAPANEL


    order by newID())PRINT '  APPLIED TO PRIORITY: ['+CAST(@PRIORITY AS VARCHAR(MAX))+']  |  PACKAGEVERSION: ['+@LPackage+']  |  DATAPANEL: ['+@LDatapanel+']  |  WHERE APPEALCODE: ['+@APPEALCODE+']: ' + CAST(@@ROWCOUNT AS VARCHAR(MAX))UPDATE EXPORT SET


    PACKAGEVERSION = @RPackage,    DATAPANEL = @RDatapanel


    WHERE UniqueID IN (SELECT TOP 100 Percent UniqueID FROM EXPORT WHEREPriority = @PRIORITY AND


    packageversion = @PACKAGEVERSION AND    DATAPANEL = @DATAPANEL


    order by newID())PRINT '  APPLIED TO PRIORITY: ['+CAST(@PRIORITY AS VARCHAR(MAX))+']  |  PACKAGEVERSION: ['+@RPackage+']  |  DATAPANEL: ['+@RDatapanel+']  |  WHERE APPEALCODE: ['+@APPEALCODE+']: ' + CAST(@@ROWCOUNT AS VARCHAR(MAX))FETCH NEXT FROM PACKAGESPLIT INTO @PRIORITY,@PACKAGEVERSION,@DATAPANEL,@APPEALCODE  


  ENDCLOSE PACKAGESPLIT


  DEALLOCATE PACKAGESPLITEND
