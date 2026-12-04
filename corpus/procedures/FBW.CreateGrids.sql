USE [99998F - FBW Training - RV]
GO

/****** Object:  StoredProcedure [FBW].[CreateGrids]    Script Date: 12/4/2026 2:40:50 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:      Daniel Mullin (originally Anton Hofman)
-- Create date: May 1, 2025
-- Description: GRID CALCULATIONS FOR [CMHA] Segmentation
-- =============================================
ALTER PROCEDURE [FBW].[CreateGrids]
AS
BEGIN
    PRINT ('----Running Grids Calculations----')
    SET NOCOUNT ON

    --Template
    /*
    UPDATE E SET
        E.ASK1 = ,
        E.ASK2 = ,
        E.ASK3 = ,
        E.ASK4 =
    FROM Export E
    WHERE E.DonationMatrix Like ''
    */

    --Regular MIN Ask
    declare @minAsk1 int = 25
    declare @minAsk2 int = 50
    declare @minAsk3 int = 75
    declare @minAsk4 int = null

    --Regular MAX Ask
    declare @maxAsk1 int = 1000
    declare @maxAsk2 int = 1250
    declare @maxAsk3 int = 1500
    declare @maxAsk4 int = null

    --Clear All
    UPDATE E SET
        E.Ask1 = Null,
        E.Ask2 = Null,
        E.Ask3 = Null,
        E.Ask4 = Null
    FROM Export E

    UPDATE E SET
        E.ASK1 = 25,
        E.ASK2 = 50,
        E.ASK3 = 75,
        E.ASK4 = NULL
    FROM Export E
    WHERE E.DonationMatrix Like 'Minimum Ask'
    PRINT ('    Minimum Ask: ' + cast(@@ROWCOUNT as varchar(max)))

    UPDATE E SET
        E.ASK1 = 250,
        E.ASK2 = 375,
        E.ASK3 = 500,
        E.ASK4 = NULL
    FROM Export E
    WHERE E.DonationMatrix Like 'High Value Default'
    PRINT ('    High Value Default: ' + cast(@@ROWCOUNT as varchar(max)))

    ---- Upgrade
    UPDATE E SET
        E.ASK1 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk1, IIf(E.[LastGiftAmount] < 35, @minAsk1, [FBW].GridCalc(E.[LastGiftAmount], 1.25, 5, @minAsk1, @minAsk1, 'UP', 0))),
        E.ASK2 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk2, IIf(E.[LastGiftAmount] < 35, @minAsk2, [FBW].GridCalc(E.[LastGiftAmount], 1.5, 5, @minAsk1, @minAsk2, 'UP', 0))),
        E.ASK3 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk3, IIf(E.[LastGiftAmount] < 35, @minAsk3, [FBW].GridCalc(E.[LastGiftAmount], 1.75, 5, @minAsk1, @minAsk3, 'UP', 0)))
    FROM Export E
    WHERE E.DonationMatrix = 'Upgrade'
    PRINT ('    Upgrade: ' + cast(@@ROWCOUNT as varchar(max)))

    -- No Upgrade
    UPDATE E SET
        E.ASK1 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk1, IIf(E.[LastGiftAmount] < 35, @minAsk1, [FBW].GridCalc(E.[LastGiftAmount], 1, 5, @minAsk1, @minAsk1, 'UP', 0))),
        E.ASK2 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk2, IIf(E.[LastGiftAmount] < 35, @minAsk2, [FBW].GridCalc(E.[LastGiftAmount], 1.25, 5, @minAsk1, @minAsk2, 'UP', 0))),
        E.ASK3 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk3, IIf(E.[LastGiftAmount] < 35, @minAsk3, [FBW].GridCalc(E.[LastGiftAmount], 1.5, 5, @minAsk1, @minAsk3, 'UP', 0)))
    FROM Export E
    WHERE E.DonationMatrix = 'No Upgrade'
    PRINT ('    No Upgrade: ' + cast(@@ROWCOUNT as varchar(max)))

    -- High Value Prospect Stretch Ask
    UPDATE E SET
        E.ASK1 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk1, IIf(E.[LastGiftAmount] < 35, @minAsk1, [FBW].GridCalc(E.[LastGiftAmount], 1.50, 5, @minAsk1, @minAsk1, 'UP', 0))),
        E.ASK2 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk2, IIf(E.[LastGiftAmount] < 35, @minAsk2, [FBW].GridCalc(E.[LastGiftAmount], 1.75, 5, @minAsk1, @minAsk2, 'UP', 0))),
        E.ASK3 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk3, IIf(E.[LastGiftAmount] < 35, @minAsk3, [FBW].GridCalc(E.[LastGiftAmount], 2, 5, @minAsk1, @minAsk3, 'UP', 0)))
    FROM Export E
    WHERE E.DonationMatrix = 'High Value Prospect Stretch Ask'
    PRINT ('    High Value Prospect Stretch Ask: ' + cast(@@ROWCOUNT as varchar(max)))

    -- Upgrade
    UPDATE E SET
        E.ASK1 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk1, IIf(E.[LastGiftAmount] < 35, @minAsk1, [FBW].GridCalc(E.[LastGiftAmount], 1.25, 5, @minAsk1, @minAsk1, 'UP', 0))),
        E.ASK2 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk2, IIf(E.[LastGiftAmount] < 35, @minAsk2, [FBW].GridCalc(E.[LastGiftAmount], 1.5, 5, @minAsk1, @minAsk2, 'UP', 0))),
        E.ASK3 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk3, IIf(E.[LastGiftAmount] < 35, @minAsk3, [FBW].GridCalc(E.[LastGiftAmount], 1.75, 5, @minAsk1, @minAsk3, 'UP', 0)))
    FROM Export E
    WHERE E.DonationMatrix in ('Upgrade', 'Control Upgrade')
    PRINT ('    Upgrade: ' + cast(@@ROWCOUNT as varchar(max)))

    -- No Upgrade
    UPDATE E SET
        E.ASK1 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk1, IIf(E.[LastGiftAmount] < 35, @minAsk1, [FBW].GridCalc(E.[LastGiftAmount], 1, 5, @minAsk1, @minAsk1, 'UP', 0))),
        E.ASK2 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk2, IIf(E.[LastGiftAmount] < 35, @minAsk2, [FBW].GridCalc(E.[LastGiftAmount], 1.25, 5, @minAsk1, @minAsk2, 'UP', 0))),
        E.ASK3 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk3, IIf(E.[LastGiftAmount] < 35, @minAsk3, [FBW].GridCalc(E.[LastGiftAmount], 1.5, 5, @minAsk1, @minAsk3, 'UP', 0)))
    FROM Export E
    WHERE E.DonationMatrix in ('No Upgrade', 'Control No Upgrade')
    PRINT ('    No Upgrade: ' + cast(@@ROWCOUNT as varchar(max)))

    -- Test Upgrade
    UPDATE E SET
        E.ASK1 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk1, IIf(E.[LastGiftAmount] < 35, @minAsk1, [FBW].GridCalc(E.[LastGiftAmount], 1.5, 5, @minAsk1, @minAsk1, 'UP', 0))),
        E.ASK2 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk2, IIf(E.[LastGiftAmount] < 35, @minAsk2, [FBW].GridCalc(E.[LastGiftAmount], 1.75, 5, @minAsk1, @minAsk2, 'UP', 0))),
        E.ASK3 = IIf(E.[LastGiftAmount] >= @maxAsk1, @maxAsk3, IIf(E.[LastGiftAmount] < 35, @minAsk3, [FBW].GridCalc(E.[LastGiftAmount], 2, 5, @minAsk1, @minAsk3, 'UP', 0)))
    FROM Export E
    WHERE E.DonationMatrix = 'Test Upgrade'
    PRINT ('    Test Upgrade: ' + cast(@@ROWCOUNT as varchar(max)))

    -- Test No Upgrade
    UPDATE E SET
        E.ASK1 = IIf(E.[LastGiftAmount] >= 1000, 1000, IIf(E.[LastGiftAmount] < 35, @minAsk1, [FBW].GridCalc(E.[LastGiftAmount], 1, 5, @minAsk1, @minAsk1, 'UP', 0))),
        E.ASK2 = IIf(E.[LastGiftAmount] >= 1000, 1500, IIf(E.[LastGiftAmount] < 35, @minAsk2, [FBW].GridCalc(E.[LastGiftAmount], 1.5, 5, @minAsk1, @minAsk2, 'UP', 0))),
        E.ASK3 = IIf(E.[LastGiftAmount] >= 1000, 1750, IIf(E.[LastGiftAmount] < 35, @minAsk3, [FBW].GridCalc(E.[LastGiftAmount], 1.75, 5, @minAsk1, @minAsk3, 'UP', 0)))
    FROM Export E
    WHERE E.DonationMatrix = 'Test No Upgrade'
    PRINT ('    Test No Upgrade: ' + cast(@@ROWCOUNT as varchar(max)))

    --Low Value Default Grid
    UPDATE Export SET
        Export.ASK1 = '60',
        Export.ASK2 = '75',
        Export.ASK3 = '100'
    WHERE Export.DonationMatrix = 'LV Default Grid'
    PRINT ('    LV Default Grid: ' + cast(@@ROWCOUNT as varchar(max)))

    -- Static Ask ($25/$50/$75)
    UPDATE Export
    SET
        Ask1 = 25,
        Ask2 = 50,
        Ask3 = 75
    WHERE DonationMatrix = 'Static Ask ($25/$50/$75)'

    PRINT ('---')

    -- Tangibility Number of meals (1$ = 2 meals) ----
    UPDATE E SET
        E.Custom9  = Format(([ask1] * 2), '#,###'),
        E.Custom10 = Format(([ask2] * 2), '#,###'),
        E.Custom11 = Format(([ask3] * 2), '#,###')
    FROM Export E
    WHERE E.Ask1 IS NOT NULL
    PRINT ('    Added Tangibility: ' + cast(@@ROWCOUNT as varchar(max)))

    PRINT ('---')

    --Regular Donor Static Monthly Grid
    UPDATE E SET
        E.MonthlyAsk1 = '30.41',
        E.MonthlyAsk2 = '45.63',
        E.MonthlyAsk3 = '91.25'
    FROM EXPORT E
        INNER JOIN tblSegments TS ON E.Priority = TS.Priority
    WHERE TS.MonthlyMatrix LIKE '%Regular Donor Static%'
    PRINT ('    Regular Donor Static Monthly Grid: ' + cast(@@ROWCOUNT as varchar(max)))

    --High Value Static Monthly Grid
    UPDATE E SET
        E.MonthlyAsk1 = '45.63',
        E.MonthlyAsk2 = '91.25',
        E.MonthlyAsk3 = '182.50'
    FROM EXPORT E
        INNER JOIN tblSegments TS ON E.Priority = TS.Priority
    WHERE TS.MonthlyMatrix LIKE '%High Value Static%'
    PRINT ('    High Value Static Monthly Grid: ' + cast(@@ROWCOUNT as varchar(max)))

    UPDATE EXPORT SET
        ASK1 = 1000,
        ASK2 = CASE WHEN DonationMatrix <> 'Test No Upgrade' THEN 1250 ELSE 1500 END,
        ASK3 = CASE WHEN DonationMatrix <> 'Test No Upgrade' THEN 1500 ELSE 1750 END,
        ASK4 = NULL
    WHERE ASK1 > 1000

END
GO
