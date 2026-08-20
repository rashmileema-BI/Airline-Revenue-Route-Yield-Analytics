import pandas as pd
import numpy as np
from datetime import datetime, timedelta

np.random.seed(42)

# 1. Routes and Flight Definitions
routes = [
    {"flight_num": "UL101", "orig": "CMB", "dest": "MLE", "dist_km": 778, "cap": 180, "base_fare": 150},
    {"flight_num": "UL503", "orig": "CMB", "dest": "LHR", "dist_km": 8710, "cap": 297, "base_fare": 850},
    {"flight_num": "UL880", "orig": "CMB", "dest": "CAN", "dist_km": 4020, "cap": 297, "base_fare": 420},
    {"flight_num": "UL306", "orig": "CMB", "dest": "SIN", "dist_km": 2750, "cap": 180, "base_fare": 280},
    {"flight_num": "UL121", "orig": "CMB", "dest": "MAA", "dist_km": 646, "cap": 150, "base_fare": 110},
    {"flight_num": "UL225", "orig": "CMB", "dest": "DXB", "dist_km": 3290, "cap": 297, "base_fare": 390},
]

start_date = datetime(2025, 1, 1)
flights_data = []
flight_id_counter = 1000

for day in range(120): # 120 days of operational flights
    current_date = start_date + timedelta(days=day)
    is_weekend = current_date.weekday() >= 5
    
    for r in routes:
        # Seasonality / demand variance
        demand_factor = np.random.uniform(0.75, 1.15) * (1.10 if is_weekend else 1.0)
        booked_pax = int(min(r["cap"], r["cap"] * demand_factor * np.random.uniform(0.70, 0.98)))
        
        # Weighted fare simulation
        avg_fare = r["base_fare"] * np.random.uniform(0.85, 1.35)
        revenue = booked_pax * avg_fare
        fuel_cost = r["dist_km"] * np.random.uniform(18.0, 24.0)

        flights_data.append({
            "FlightID": flight_id_counter,
            "FlightNumber": r["flight_num"],
            "Origin": r["orig"],
            "Destination": r["dest"],
            "FlightDate": current_date.strftime("%Y-%m-%d"),
            "AvailableSeats": r["cap"],
            "DistanceKM": r["dist_km"],
            "BookedPassengers": booked_pax,
            "TotalRevenue": round(revenue, 2),
            "OperationalCost": round(fuel_cost, 2)
        })
        flight_id_counter += 1

df = pd.DataFrame(flights_data)
df.to_csv("flight_revenue_performance.csv", index=False)
print("Successfully generated flight_revenue_performance.csv with", len(df), "rows.")
