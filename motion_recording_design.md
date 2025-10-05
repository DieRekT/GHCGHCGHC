# Motion Recording Design

## Architecture Overview

The motion recording system implements a robust, production-ready motion-triggered recording pipeline with the following key components:

### Core Components

1. **Ring Buffer**: Fixed-duration RAM buffer for pre-motion recording
2. **Event State Machine**: Manages recording lifecycle with anti-dither and chaining
3. **Motion Detector**: Reliable OpenCV-based motion detection with optional zones
4. **Segmented Writer**: Threaded writer with continuous recording during long events

### Data Flow

```
Camera Frame → Ring Buffer → Motion Detector → Event State Machine → Segmented Writer → MP4 Files
```

## Key Features

### Pre-Motion Buffer (5s default)
- Maintains 5 seconds of frames in RAM before motion detection
- Ensures no motion events are missed due to detection delay
- Dumped to file when motion is first detected

### Post-Motion Buffer (30s default)
- Continues recording for 30 seconds after motion stops
- Captures any delayed activity or lingering objects
- Prevents premature cutoffs

### Anti-Dither System (5s default)
- Prevents rapid start/stop cycles during intermittent motion
- If motion stops for <5 seconds and resumes, chains into single event
- Reduces file fragmentation and improves storage efficiency

### Event Chaining
- Multiple motion events within anti-dither window become one continuous recording
- Seamless transitions without frame gaps
- Maintains chronological integrity

### Segmentation
- Long events (>30 minutes) are split into multiple files
- No frame loss at segment boundaries
- Consistent naming convention for easy management

## Default Parameters

| Parameter | Default | Rationale |
|-----------|---------|-----------|
| `pre_buffer_s` | 5 | Sufficient to capture motion start without excessive RAM usage |
| `post_buffer_s` | 30 | Allows for lingering objects and delayed reactions |
| `anti_dither_s` | 5 | Prevents rapid cycling while maintaining responsiveness |
| `segment_max_minutes` | 30 | Balances file manageability with continuous recording |
| `min_motion_frames` | 3 | Requires 3 consecutive motion frames to trigger (reduces false positives) |
| `min_contour_area_px` | 1200 | Filters out small movements like shadows or camera shake |

## Threading Model

### Main Thread
- Camera capture and frame processing
- Motion detection
- Event state machine updates

### Writer Thread
- Dedicated thread for file I/O operations
- Queue-based frame buffering
- Safe shutdown with remaining frame flush

### Thread Safety
- Ring buffer: Thread-safe with proper locking
- Event state: Atomic state transitions
- Writer: Queue-based with thread-safe operations

## State Machine

```
IDLE → MOTION_DETECTED → RECORDING → POST_BUFFER → IDLE
  ↑                                        ↓
  └────────── ANTI_DITHER ←────────────────┘
```

### States
- **IDLE**: No motion detected, ring buffer collecting
- **MOTION_DETECTED**: Motion confirmed, starting recording
- **RECORDING**: Actively recording frames to disk
- **POST_BUFFER**: Motion stopped, recording continues for post-buffer duration
- **ANTI_DITHER**: Brief pause in motion, may chain with next event

## Graceful Shutdown

1. Signal all components to stop accepting new frames
2. Flush remaining frames in ring buffer to current recording
3. Complete current recording with proper file closure
4. Wait for writer thread to finish all pending operations
5. Clean up resources and close file handles

## File Naming Convention

Format: `YYYY-MM-DD_HH-MM-SS__cam=<camera>__evt=motion__seg=<nn>.mp4`

Examples:
- `2025-09-25_14-30-15__cam=cam0__evt=motion__seg=01.mp4`
- `2025-09-25_14-30-45__cam=cam0__evt=motion__seg=02.mp4`

## Performance Considerations

- Ring buffer size: ~75MB for 5 seconds at 720p@15fps
- Motion detection: Downscaled frames for efficiency (configurable)
- Writer thread: Prevents I/O blocking of main capture loop
- Memory management: Automatic cleanup of old buffers

## Integration Points

- **GUI Integration**: Optional feature flag in main application
- **Configuration**: JSON-based settings with validation
- **Logging**: Comprehensive event logging for debugging
- **Testing**: CLI demo and unit tests for verification
