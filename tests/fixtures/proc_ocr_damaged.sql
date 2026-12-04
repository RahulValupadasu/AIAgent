CREATE PROCEDURE dbo.BuildSegments @JobID INT AS
BEGIN
  SELECT SegmentCode, AskGr1dID, Pane1Type
  FROM dbo.tb1Segments
  WHERE JobID = @JobID AND SuppressionF1ag = O
    AND LifetimeGift ≥ 1000
    AND DonorName = ‘Smith’
    AND PanelType ≠ “Control”;
END
