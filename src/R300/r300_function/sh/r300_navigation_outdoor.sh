#!/bin/bash
source /home/amov/cartographer_ws/devel_isolated/cartographer_ros/setup.bash
source /home/amov/amovcar/devel/setup.bash

# r300_navigation_outdoor
# Main MAVROS link is Pixhawk TELEM2 -> TTL-USB -> IPC.
FCU_URL="${1:-/dev/ttyUSB0:57600}"

# Choose IMU topic automatically to reduce on-site trial-and-error.
# Priority:
#   1) /mavros/imu/data (recommended when MAVROS is up)
#   2) /imu/data        (common for standalone IMU drivers)
# Fallback will still use /mavros/imu/data, but we'll print a hint.
IMU_TOPIC="/mavros/imu/data"
USE_IMU="true"
if rostopic list 2>/dev/null | grep -qx "/mavros/imu/data"; then
	IMU_TOPIC="/mavros/imu/data"
	USE_IMU="true"
	echo "[r300_outdoor] IMU topic detected: ${IMU_TOPIC}"
elif rostopic list 2>/dev/null | grep -qx "/imu/data"; then
	IMU_TOPIC="/imu/data"
	USE_IMU="true"
	echo "[r300_outdoor] IMU topic detected: ${IMU_TOPIC}"
else
	USE_IMU="false"
	echo "[r300_outdoor] IMU topic not detected yet (roscore/MAVROS may not be running)."
	echo "[r300_outdoor] Defaulting imu_topic to ${IMU_TOPIC}. If EKF has no output, try imu_topic:=/imu/data"
fi

# Wheel odom topic (confirmed on your robot as /odom). Override if needed.
WHEEL_ODOM_TOPIC="/odom"

# Use a single roslaunch entrypoint to avoid race conditions and duplicate nodes.
# Note: /use_sim_time is forced to false inside r300_outdoor_stack.launch.
roslaunch r300_function r300_outdoor_stack.launch \
	fcu_url:="${FCU_URL}" \
	imu_topic:="${IMU_TOPIC}" \
	use_imu:="${USE_IMU}" \
	wheel_odom_topic:="${WHEEL_ODOM_TOPIC}"



