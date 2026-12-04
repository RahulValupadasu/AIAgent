CREATE PROCEDURE dbo.BuildSegments @JobID INT AS
BEGIN
  SELECT SegmentCode, AskGridID, PanelType
  FROM dbo.tblSegments
  WHERE JobID = @JobID AND SuppressionFlag = 0;
END
