# Live Settings System

The Live Settings System provides instant, reliable, and predictable settings management for IDview. Settings changes apply immediately with proper validation, persistence, and rollback capabilities.

## Overview

The system is built around three core concepts:

1. **Apply Modes**: How settings changes are applied
2. **Atomic Persistence**: Reliable storage with rollback
3. **Live Controls**: Instant UI binding with debouncing

## Apply Modes

### LIVE
Settings that apply immediately when changed:
- Camera rotation, brightness, contrast, saturation
- Motion detection sensitivity and minimum area
- UI theme, density, icon scale, tooltips
- Digital zoom level

**Example**: Adjusting motion sensitivity immediately affects detection behavior.

### SOFT_RELOAD
Settings that require a component restart but don't disrupt the camera feed:
- Overlay settings (timestamp, grid, motion zones)
- HLS segment duration
- Recording quality settings (CRF, format)
- Advanced features (noise reduction, stabilization, night mode)

**Example**: Toggling timestamp overlay requires overlay component reload.

### RESTART_FEED
Settings that require camera feed restart:
- Camera device, resolution, FPS, pixel format
- RTSP URL changes
- Audio recording enable/disable

**Example**: Changing camera resolution requires stopping and restarting the camera feed.

## Architecture

### Core Components

```
src/settings/
├── schema.py          # Canonical keys, defaults, validators, apply modes
├── registry.py        # Key → ApplySpec mapping
├── runtime_apply.py   # Applier functions for each setting
├── events.py          # SettingsBus, debounce, UI thread execution
└── persistence.py     # Atomic commit/rollback wrapper

src/ui/settings/
└── controls.py        # ControlBuilder for instant UI binding
```

### Settings Flow

1. **User changes setting** → UI control triggers change
2. **Validation** → Check value against schema constraints
3. **Apply** → Run appropriate applier function
4. **Persist** → Save to storage (only if apply succeeded)
5. **Notify** → Publish event to subscribers
6. **Feedback** → Show success/error to user

## Usage Examples

### Basic Settings Change

```python
from src.settings.persistence import set_atomic

# Apply a live setting (immediate effect)
success = set_atomic("camera.rotation_degrees", 90, cam_id="cam0")
if success:
    print("✅ Rotation applied immediately")
else:
    print("❌ Failed to apply rotation")
```

### UI Control Binding

```python
from src.ui.settings.controls import ControlBuilder

# Create a control that automatically binds to settings
builder = ControlBuilder(parent_frame, cam_id="cam0")
rotation_control = builder.build("camera.rotation_degrees", "Camera Rotation")
```

### Custom Applier

```python
from src.settings.runtime_apply import get_context

def apply_custom_setting(ctx, cam_id, value):
    """Custom applier for a new setting."""
    feed = ctx.get_camera_feed(cam_id)
    if feed and hasattr(feed, 'set_custom_property'):
        feed.set_custom_property(value)
        return True
    return False
```

## Settings Keys

### Camera Settings (Per-Camera)

| Key | Type | Default | Apply Mode | Description |
|-----|------|---------|------------|-------------|
| `camera.rotation_degrees` | int | 0 | LIVE | Camera rotation (0, 90, 180, 270) |
| `camera.motion_sensitivity` | float | 0.50 | LIVE | Motion detection sensitivity (0.0-1.0) |
| `camera.min_area_px` | int | 20000 | LIVE | Minimum motion area in pixels |
| `camera.brightness` | int | 0 | LIVE | Brightness adjustment (-50 to 50) |
| `camera.contrast` | int | 0 | LIVE | Contrast adjustment (-50 to 50) |
| `camera.saturation` | int | 0 | LIVE | Saturation adjustment (-50 to 50) |
| `camera.zoom_level` | float | 1.0 | LIVE | Digital zoom level (1.0-5.0) |
| `camera.device` | str | "0" | RESTART_FEED | Camera device path/index |
| `camera.resolution` | list | [1280, 720] | RESTART_FEED | Camera resolution [width, height] |
| `camera.fps` | int | 30 | RESTART_FEED | Camera frame rate (1-60) |
| `camera.fourcc` | str | "MJPG" | RESTART_FEED | Camera pixel format |
| `camera.rtsp_url` | str | "" | RESTART_FEED | RTSP stream URL |

### Overlay Settings

| Key | Type | Default | Apply Mode | Description |
|-----|------|---------|------------|-------------|
| `overlay.timestamp` | bool | True | SOFT_RELOAD | Show timestamp overlay |
| `overlay.grid` | bool | False | SOFT_RELOAD | Show grid overlay |
| `overlay.motion_zones` | bool | False | SOFT_RELOAD | Show motion detection zones |

### Recording Settings

| Key | Type | Default | Apply Mode | Description |
|-----|------|---------|------------|-------------|
| `hls.segment_seconds` | int | 2 | SOFT_RELOAD | HLS segment duration (1-6) |
| `recording.crf` | int | 23 | SOFT_RELOAD | Recording quality (18-30) |
| `recording.format` | str | "AVI" | SOFT_RELOAD | Recording container format |
| `recording.quality_preset` | str | "medium" | SOFT_RELOAD | Quality preset |
| `recording.audio_enabled` | bool | False | RESTART_FEED | Enable audio recording |

### UI Settings (Global)

| Key | Type | Default | Apply Mode | Description |
|-----|------|---------|------------|-------------|
| `ui.theme` | str | "system" | LIVE | UI theme (system/light/dark) |
| `ui.density` | str | "comfortable" | LIVE | UI density (compact/comfortable) |
| `ui.icon_scale` | float | 1.0 | LIVE | Icon scale factor (0.8-2.0) |
| `ui.tooltips` | bool | True | LIVE | Enable tooltips |
| `ui.background_color` | str | "black" | LIVE | Background color theme |

## Error Handling

### Validation Errors
- Invalid values are rejected before application
- UI controls revert to previous value
- Error message shown to user

### Application Errors
- Runtime application failures trigger rollback
- Settings are not persisted if application fails
- UI shows error feedback

### Persistence Errors
- File system errors are handled gracefully
- Settings remain in memory until successful save
- Backup/restore mechanisms available

## Threading Safety

- All UI updates happen on the main thread
- Background operations use worker threads
- Settings bus provides thread-safe communication
- Debouncing prevents rapid-fire changes

## Testing

Run the test suite to verify functionality:

```bash
# Schema validation tests
python -m pytest tests/settings/test_schema_validators.py -v

# Live application tests
python -m pytest tests/settings/test_live_apply.py -v

# Restart feed tests
python -m pytest tests/settings/test_restart_feed.py -v

# Smoke tests
python -m pytest tests/smoke/test_toggles_live.py -v
```

## Migration from Legacy System

The live settings system is designed to work alongside the existing settings system:

1. **ConfigStore** continues to handle persistence
2. **SettingsManager** provides compatibility layer
3. **New dialogs** use ControlBuilder for instant binding
4. **Legacy dialogs** continue to work with "Apply" buttons

## Best Practices

### Adding New Settings

1. **Define in schema.py** with proper validation
2. **Add to registry.py** with appropriate apply mode
3. **Implement applier** in runtime_apply.py
4. **Add live setter** to CameraFeed class (if camera-related)
5. **Write tests** for validation and application
6. **Update documentation** with new setting

### UI Integration

1. **Use ControlBuilder** for new controls
2. **Debounce sliders** to prevent rapid changes
3. **Show per-control Apply buttons** for RESTART_FEED settings
4. **Provide immediate feedback** for all changes
5. **Handle errors gracefully** with rollback

### Performance Considerations

1. **Debounce rapid changes** (150-300ms typical)
2. **Use background threads** for heavy operations
3. **Cache frequently accessed values**
4. **Minimize UI thread blocking**
5. **Batch related changes** when possible

## Troubleshooting

### Settings Not Applying
- Check if setting requires feed restart
- Verify applier function exists and works
- Check for validation errors
- Ensure camera feed is connected

### UI Controls Not Updating
- Verify ControlBuilder is used
- Check variable binding
- Ensure debouncing is configured
- Test with simple values first

### Persistence Issues
- Check file permissions
- Verify ConfigStore is initialized
- Check for disk space
- Review error logs

### Performance Problems
- Reduce debounce frequency
- Check for blocking operations
- Profile applier functions
- Optimize validation logic
