# Outdoor stack (single roslaunch)

This repo historically used `gnome-terminal` multi-tab scripts to start outdoor navigation.
That approach is fragile on-site (race conditions, duplicate nodes, and one tab dying can cascade).

`r300_outdoor_stack.launch` provides a **single entrypoint** for real-robot outdoor navigation.

## What it starts

- MAVROS (`mavros/apm.launch`)
- Base bringup (`r300_bringup_without_gazebo.launch`), with `use_ekf:=false` to avoid `/ekf_localization` name conflicts
- Outdoor localization (`r300_outdoor_localization.launch`): EKF + navsat_transform
- Lidar (`amovcar_sensor/amovcar_lidar.launch`)
- Navigation (`r300_navigation.launch`): map_server + move_base + optional RViz

## Key safety defaults

- Forces `/use_sim_time=false` (outdoor is wall-time)
- Allows switching EKF IMU fusion:
  - `use_imu:=true` loads `config/outdoor_ekf_localization.yaml` (contains `imu0*`)
  - `use_imu:=false` loads `config/outdoor_ekf_odom_only.yaml` (**no imu0 keys**, avoids parameter residue and accidental subscription to topic `/`)

## MAVROS EOF / crash notes

If you see `serial0: receive: End of file`:

1. Test MAVROS **alone** first (no other launches) to ensure the serial link is stable.
2. Check whether another process is opening the same device (`/dev/ttyUSB0`).
3. Ensure the FCU serial baud rate matches the `fcu_url` settings.

## Script entry

`sh/r300_navigation_outdoor.sh` now launches this stack instead of spawning multiple terminal tabs.

