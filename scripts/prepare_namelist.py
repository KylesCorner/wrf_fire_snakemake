#!/usr/bin/env python3
import f90nml
import pandas as pd
import sys
import os
import csv

fire_id = sys.argv[1]
csv_path = sys.argv[2]
template_nml = sys.argv[3]
output_nml = sys.argv[4]

# Ensure output directory exists
out_dir = os.path.dirname(output_nml)
os.makedirs(out_dir, exist_ok=True)

# Load fire CSV
row = None
with open(csv_path, newline='') as f:
    reader = csv.DictReader(f)
    for r in reader:
        if r['fire_id'] == fire_id:
            row = r
            break

if row is None:
    raise ValueError(f"No fire with id '{fire_id}' found in {csv_path}")

#row = row.iloc[0]

# Load namelist template
nml = f90nml.read(template_nml)

#
# Update namelist fields
#
# Extract centroid lat/lon
centroid_lat = float(row["lat"])
centroid_lon = float(row["lon"])


# -------------------------
# Grid configuration (match your namelist)
# -------------------------
nx = nml["domains"]["e_we"][0]     # 103
ny = nml["domains"]["e_sn"][0]     # 103
dx = float(nml["domains"]["dx"])   # 50 m
dy = float(nml["domains"]["dy"])   # 50 m

# -------------------------
# Ideal grid placement
#
# We center the fire at the center of the domain:
# (nx/2, ny/2)
# -------------------------

x_center = nx / 2.0
y_center = ny / 2.0

# Fire ignition location
nml["fire"]["fire_ignition_start_x1"] = x_center
nml["fire"]["fire_ignition_end_x1"]   = x_center

nml["fire"]["fire_ignition_start_y1"] = y_center
nml["fire"]["fire_ignition_end_y1"]   = y_center

# update start date/time
start = pd.to_datetime(row["start_date"])
end   = pd.to_datetime(row["end_date"])

nml["time_control"]["start_year"]  = start.year
nml["time_control"]["start_month"] = start.month
nml["time_control"]["start_day"]   = start.day
nml["time_control"]["start_hour"]  = start.hour

nml["time_control"]["end_year"]  = end.year
nml["time_control"]["end_month"] = end.month
nml["time_control"]["end_day"]   = end.day
nml["time_control"]["end_hour"]  = end.hour

#
# Fire ignition based on CSV
#


#
# Save output
#
nml.write(output_nml, force=True)

print(f"[generate_namelist] Wrote namelist to {output_nml}")

