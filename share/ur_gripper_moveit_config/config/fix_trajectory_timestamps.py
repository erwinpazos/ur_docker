#!/usr/bin/env python3
"""
Fix trajectory timestamps to ensure strictly increasing times.
This solves the "Time between points 0 and 1 is not strictly increasing" error.
"""

def fix_trajectory_timestamps(plan_response):
    """Post-process a planned trajectory to fix timestamp issues."""
    trajectory = plan_response.trajectory.joint_trajectory
    
    if not trajectory.points or len(trajectory.points) < 2:
        return plan_response
    
    min_dt = 0.01  # Minimum 10ms between points
    
    # Ensure first point has at least min_dt
    if trajectory.points[0].time_from_start.sec == 0 and trajectory.points[0].time_from_start.nanosec == 0:
        trajectory.points[0].time_from_start.nanosec = int(min_dt * 1e9)
    
    # Ensure all consecutive points have strictly increasing times
    for i in range(1, len(trajectory.points)):
        prev_time = (trajectory.points[i-1].time_from_start.sec + 
                     trajectory.points[i-1].time_from_start.nanosec / 1e9)
        curr_time = (trajectory.points[i].time_from_start.sec + 
                     trajectory.points[i].time_from_start.nanosec / 1e9)
        
        if curr_time <= prev_time:
            new_time = prev_time + min_dt
            trajectory.points[i].time_from_start.sec = int(new_time)
            trajectory.points[i].time_from_start.nanosec = int((new_time - int(new_time)) * 1e9)
    
    return plan_response
