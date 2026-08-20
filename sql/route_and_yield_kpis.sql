-- =========================================================================
-- Airline Commercial Analytics & Yield Performance View
-- Author: Rashmi Leema
-- Target Metrics: Load Factor %, RASK, CASK, Yield per RPK
-- =========================================================================

CREATE OR ALTER VIEW vw_FlightRouteCommercialPerformance AS
WITH RouteMetrics AS (
    SELECT 
        FlightID,
        FlightNumber,
        Origin + '-' + Destination AS Route,
        Origin,
        Destination,
        CAST(FlightDate AS DATE) AS FlightDate,
        AvailableSeats,
        BookedPassengers,
        DistanceKM,
        TotalRevenue,
        OperationalCost,
        -- Available Seat Kilometers (Capacity metric)
        (AvailableSeats * DistanceKM) AS ASK,
        -- Revenue Passenger Kilometers (Traffic metric)
        (BookedPassengers * DistanceKM) AS RPK
    FROM dbo.FlightRevenuePerformance
)
SELECT 
    FlightID,
    FlightNumber,
    Route,
    Origin,
    Destination,
    FlightDate,
    AvailableSeats,
    BookedPassengers,
    DistanceKM,
    -- Commercial KPIs
    CAST((BookedPassengers * 100.0) / NULLIF(AvailableSeats, 0) AS DECIMAL(5, 2)) AS LoadFactorPct,
    TotalRevenue,
    OperationalCost,
    (TotalRevenue - OperationalCost) AS RouteContributionMargin,
    -- RASK: Revenue per Available Seat Kilometer (Unit Revenue)
    CAST(TotalRevenue / NULLIF(ASK, 0) AS DECIMAL(10, 4)) AS RASK,
    -- CASK: Cost per Available Seat Kilometer (Unit Cost)
    CAST(OperationalCost / NULLIF(ASK, 0) AS DECIMAL(10, 4)) AS CASK,
    -- Yield: Average revenue earned per passenger-kilometer
    CAST(TotalRevenue / NULLIF(RPK, 0) AS DECIMAL(10, 4)) AS Yield_Per_RPK
FROM RouteMetrics;
GO

-- Identify flights suffering from Yield Dilution (High PLF but Low Unit Revenue)
SELECT 
    Route,
    COUNT(FlightID) AS DilutedFlightsCount,
    AVG(LoadFactorPct) AS AvgLoadFactor,
    AVG(Yield_Per_RPK) AS AvgYield,
    AVG(RASK) AS AvgRASK
FROM vw_FlightRouteCommercialPerformance
WHERE LoadFactorPct >= 85.0 AND Yield_Per_RPK < 0.0800
GROUP BY Route
ORDER BY DilutedFlightsCount DESC;
