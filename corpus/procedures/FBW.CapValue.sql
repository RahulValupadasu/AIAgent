USE [99998F - FBW Training - RV]GO/****** Object:  UserDefinedFunction [FBW].[CapValue]    Script Date: 12/4/2026 2:34:43 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGO-- =============================================-- Author:    Anton Hofman-- Create date: July 24, 2023-- Description:  VBA Function Port from UNHCR Segmentation-- =============================================ALTER FUNCTION [FBW].[CapValue](@curGridValue money,@curCapValue money)RETURNS moneyASBEGINdeclare @result moneyIF (@curCapValue = 0)BEGINset @result = @curGridValue


  ENDELSEBEGINIF @curGridValue >= @curCapValue


    BEGINSET @result = NULLENDELSEBEGINset @result = @curGridValue


    ENDENDRETURN @RESULTEND
