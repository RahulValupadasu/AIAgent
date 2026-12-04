USE [99998F - FBW Training - RV]GO/****** Object:  UserDefinedFunction [FBW].[GridCalc]    Script Date: 12/4/2026 2:42:56 PM ******/SET ANSI_NULLS ONGOSET QUOTED_IDENTIFIER ONGO-- =============================================-- Author:    Anton Hofman-- Create date: July 24, 2023-- Description: VBA Function Port from UNHCR Segmentation-- =============================================ALTER FUNCTION [FBW].[GridCalc] (


@curBaseValue DECIMAL(15,2),  @dblMultiplier DECIMAL(15,2),  @lngFactor DECIMAL(15,2),  @curMinBaseValue DECIMAL(15,2),  @curMinAsk DECIMAL(15,2),  @strDirection nvarchar(8),  @curNoValueToExceed DECIMAL(15,2))returns MONEYasBEGINdeclare @Temp DECIMAL(30,10)declare @Result DECIMAL(15,2)IF (@curBaseValue < @curMinBaseValue)BEGINSet @Result = [FBW].[CapValue](@curMinAsk, @curNoValueToExceed)ENDELSEBEGINset @Temp = (@curBaseValue * @dblMultiplier / @lngFactor)IF (@Temp = cast(@Temp as int))BEGINSet @Result = [FBW].[CapValue](@curBaseValue * @dblMultiplier, @curNoValueToExceed)ENDELSEBEGINIF(@strDirection LIKE 'UP')BEGINset @Temp = cast(@Temp as int)+1


            Set @Result = [FBW].[CapValue](@Temp * @lngFactor, @curNoValueToExceed)ENDIF(@strDirection LIKE 'DOWN')BEGINset @Temp = cast(@Temp as int)Set @Result = [FBW].[CapValue](@Temp * @lngFactor, @curNoValueToExceed)ENDIF(@strDirection LIKE 'NEAREST')BEGINset @Temp = Round((@curBaseValue * @dblMultiplier / @lngFactor),0) * @lngFactor


            Set @Result = [FBW].[CapValue](@Temp, @curNoValueToExceed)ENDENDENDRETURN @ResultEND
