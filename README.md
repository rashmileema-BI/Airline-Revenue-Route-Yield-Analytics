# Airline-Revenue-Route-Yield-Analytics
# ✈️ Airline Revenue Management & Route Yield Analytics Platform

[![SQL](https://img.shields.io/badge/SQL-SSMS%20%7C%20PostgreSQL-blue?logo=postgresql)](https://github.com/rashmileema-BI)
[![PowerBI](https://img.shields.io/badge/Power_BI-DAX_Modeling-F2C811?logo=powerbi)](https://github.com/rashmileema-BI)
[![Python](https://img.shields.io/badge/Python-Data_Simulation-3776AB?logo=python)](https://github.com/rashmileema-BI)

An enterprise-grade commercial aviation analytics solution designed to monitor route performance, model booking curve pickup pace, optimize fare-class inventory, and maximize network unit revenue (RASK).

---

## 🛠️ Tech Stack

* **Database & Querying:** SQL (SSMS / PostgreSQL)
* **Business Intelligence:** Power BI, Power Query (M)
* **Analytical Calculations:** Advanced DAX (Star Schema, Dynamic Metric Segmentation)
* **Data Generation:** Python (Flight & Booking Transaction Simulation)

---

## 🎯 Core Business Problems Solved

1. **Yield Dilution Detection:** Identifies routes with high seat occupancy but low unit yield, enabling revenue managers to restrict low-fare booking buckets.
2. **Booking Pace Tracking:** Benchmarks live pickup pace against seasonal historical curves to forecast close-in passenger spill and unconstrained demand.
3. **Route & Station Margin Evaluation:** Computes **RASK** (*Revenue per Available Seat Kilometer*), **CASK** (*Cost per ASK*), and **Seat Load Factor (%)** to support commercial network decisions.

---

## 📊 Dimensional Data Model (Star Schema)

* **Fact Tables:**
  * `FactFlightLegs`: Operational flight instances (Available Seats, Distance, Fuel Cost, Departure Time).
  * `FactBookings`: Transaction-level reservations (Fare Class / RBD, Ticket Revenue, Booking Date).
* **Dimension Tables:**
  * `DimRoute`: Origin, Destination, Distance (KM), Regional Market.
  * `DimFareClass`: Cabin (Economy/Business), Booking Code (Y, B, M, K, etc.), Fare Type.
  * `DimCalendar`: Standard date dimension with seasonal flags.

---

## 💻 Key SQL Logic: Route Performance View

```sql
WITH FlightMetrics AS (
    SELECT 
        f.FlightNumber,
        f.OriginAirport,
        f.DestinationAirport,
        f.FlightDate,
        f.AvailableSeats,
        f.DistanceKM,
        SUM(b.BookedPassengers) AS TotalPassengers,
        SUM(b.TotalFareRevenue) AS TotalRevenue,
        (f.AvailableSeats * f.DistanceKM) AS ASK,
        (SUM(b.BookedPassengers) * f.DistanceKM) AS RPK
    FROM DimFlight f
    JOIN FactBookings b ON f.FlightID = b.FlightID
    GROUP BY f.FlightNumber, f.OriginAirport, f.DestinationAirport, f.FlightDate, f.AvailableSeats, f.DistanceKM
)
SELECT 
    FlightNumber,
    OriginAirport + '-' + DestinationAirport AS Route,
    FlightDate,
    TotalPassengers,
    CAST(TotalPassengers * 100.0 / AvailableSeats AS DECIMAL(5,2)) AS LoadFactorPct,
    TotalRevenue,
    CAST(TotalRevenue / NULLIF(RPK, 0) AS DECIMAL(10,4)) AS Yield_Per_RPK,
    CAST(TotalRevenue / NULLIF(ASK, 0) AS DECIMAL(10,4)) AS RASK
FROM FlightMetrics;
