#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""Publish a simulated NavSatFix for outdoor navigation pipeline testing.

This is meant for quick integration tests when real RTK/MAVROS GPS is unavailable.
It publishes sensor_msgs/NavSatFix on /fake_gps/fix.

Usage (example):
  rosrun r300_function fake_gps_fix.py _latitude:=31.2304 _longitude:=121.4737 _rate:=5

Notes:
- The values are static by default (no motion).
- For move_base integration, you mainly want navsat_transform_node + EKF to run and produce map->odom TF.
"""

import rospy
from sensor_msgs.msg import NavSatFix, NavSatStatus


def main():
    rospy.init_node('fake_gps_fix')

    lat = rospy.get_param('~latitude', 31.2304)
    lon = rospy.get_param('~longitude', 121.4737)
    alt = rospy.get_param('~altitude', 0.0)
    frame_id = rospy.get_param('~frame_id', 'gps')
    rate_hz = float(rospy.get_param('~rate', 5.0))

    pub = rospy.Publisher('/fake_gps/fix', NavSatFix, queue_size=1, latch=True)

    msg = NavSatFix()
    msg.header.frame_id = frame_id
    msg.status.status = NavSatStatus.STATUS_FIX
    msg.status.service = NavSatStatus.SERVICE_GPS
    msg.latitude = float(lat)
    msg.longitude = float(lon)
    msg.altitude = float(alt)

    # Very rough covariance: ~0.5m std dev in lat/lon projected (not exact). Adjust as needed.
    msg.position_covariance_type = NavSatFix.COVARIANCE_TYPE_DIAGONAL_KNOWN
    msg.position_covariance[0] = 0.25
    msg.position_covariance[4] = 0.25
    msg.position_covariance[8] = 1.0

    r = rospy.Rate(rate_hz)
    while not rospy.is_shutdown():
        msg.header.stamp = rospy.Time.now()
        pub.publish(msg)
        r.sleep()


if __name__ == '__main__':
    main()

