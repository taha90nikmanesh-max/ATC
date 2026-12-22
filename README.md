# ATC Simulator — Atlanta Scenario (0.3)

A Godot 4 prototype for a fictional air-traffic-control game set at **Hartsfield–Jackson Atlanta International Airport (ATL / KATL)**.

## Airport represented
The game map includes a simplified, non-navigation schematic inspired by ATL's publicly documented layout:
- Five parallel east-west runways: 08L/26R, 08R/26L, 09L/27R, 09R/27L and 10/28.
- A central passenger terminal and concourses T, A, B, C, D, E and F.
- Simplified taxiway connectors and ramp areas with basic ground movement.

Runway names and the five-runway arrangement are based on public airport information. The in-game geometry is schematic and is not an accurate-to-scale airport diagram.

## Run
1. Install Godot 4.3 or newer.
2. Open `project.godot` in Godot.
3. Press F6 or F5.

## Version 0.3 — Ground Control
- Three fictional ground aircraft on the schematic terminal/ramp taxiway area.
- Select ground targets independently from airborne traffic.
- Start taxi movement and issue hold-position commands.
- Ground targets are shown separately from airborne radar targets.
- Ground-control controls are simplified game mechanics; no real taxiway names or clearances are represented.

## Prototype features
- ATL-inspired airport overview with five runways.
- Moving fictional aircraft targets.
- Select aircraft by clicking a radar target.
- Issue simplified heading, altitude and speed commands.
- Basic proximity alert and traffic status.
- Training timer and score display.

## Safety and accuracy notice
This is an entertainment prototype with fictional traffic and simplified mechanics. It is **not** an aviation training product and must never be used for real-world air traffic control, navigation, or operational decisions. It is not connected to FAA, live surveillance, weather, flight plans, or airport systems.

## Sources
- Hartsfield-Jackson Atlanta International Airport official facilities/capital plan: https://www.atl.com/
- FAA Airport Diagrams: https://www.faa.gov/air_traffic/flight_info/aeronav/digital_products/dtpp/
