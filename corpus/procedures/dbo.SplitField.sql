USE [99998F - FBW Training - RV]GO/****** Object:  StoredProcedure [dbo].[SplitField]    Script Date: 12/4/2026 2:38:29 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGO-- =============================================-- Author:    Anton Hofman-- Create date: July 25, 2023-- Description:  Language Splitting port from VBA/SQL for UNHCR Segmentation-- Justification: IF L is provided and there is an uneven splitting between packageversions, eg: P1/P2/P3 then left justification will split into P1/P2 and P3 -- Otherwise it will split into P1 and P2/P3-- =============================================ALTER PROCEDURE [dbo].[SplitField]


  @FieldValue varchar(max),  @Justification varchar(1) = nullASBEGINSET NOCOUNT ONDROP TABLE IF EXISTS tempSplitTable


  Create Table tempSplitTable (Portion varchar(max), Split varchar(Max))DROP TABLE IF EXISTS #tempSplitValue


  select [value],Row_Number() over (order by (select 0)) as RN into #tempSplitValue from string_split(@FieldValue,'/')declare @Count intIF (@Justification = 'L')BEGINSET @Count = (SELECT CEILING(COUNT(1)/2.0) from string_split(@FieldValue,'/'))ENDELSEBEGINSET @Count = (SELECT FLOOR(COUNT(1)/2.0) from string_split(@FieldValue,'/'))ENDdeclare @ECol varchar(max)declare @FCol varchar(max)select @ECol = COALESCE(@ECol+'/','') + [value] from #tempSplitValue where RN <= @Count or (@Count in (0,1) AND (Select MAX(RN) from #tempSplitValue) = 1)Insert into tempSplitTable Values ('Left',@ECol)select @FCol = COALESCE(@FCol+'/','') + [value] from #tempSplitValue where RN > @Count or (@Count in (0,1) AND (Select MAX(RN) from #tempSplitValue) = 1)Insert into tempSplitTable Values ('Right',@FCol)DROP TABLE IF EXISTS #tempSplitValueEND
