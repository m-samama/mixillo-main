# PK Battles Implementation

This implementation follows the official ZEGOCLOUD UIKit Live Streaming PK Battles documentation and example from:
https://github.com/ZEGOCLOUD/zego_uikit_prebuilt_live_streaming_example_flutter/tree/master/live_streaming_with_pkbattles

## Prerequisites ⚠️

**IMPORTANT:** Before using PK battles in production, you must:

1. Complete the integration steps by referring to the [Quick start with co-hosting](https://docs.zegocloud.com/article/14882)
2. **Contact ZEGOCLOUD Technical Support to enable the PK battle feature**

## Features Implemented

### Core PK Battle Functionality
- ✅ PK battle request and response system
- ✅ Real-time PK battle state management
- ✅ Host mute controls during PK battles
- ✅ Auto-accept option for PK requests
- ✅ Request cancellation support
- ✅ Visual indicators for PK battle status

### UI Components
- ✅ PKV2Surface: Main PK control surface for hosts
- ✅ PKRequestWidget: Send PK battle requests
- ✅ PKStopButton: Stop ongoing PK battles
- ✅ PKQuitButton: Quit PK battles
- ✅ PKRequestingList: View pending requests
- ✅ PKRequestingID: Display current request ID
- ✅ PKMuteButton: Mute/unmute PK participants

### Configuration
- ✅ Custom PK battle view builders (foreground, top, bottom)
- ✅ Grid layout for multiple hosts
- ✅ Custom avatar system with robohash.org integration
- ✅ Comprehensive event handling

## File Structure

```
lib/screen/live_stream/pk_widgets/
├── config.dart              # PK battle configuration and layout
├── events.dart              # PK event handling and state management
├── surface.dart             # Main PK control surface
├── common.dart              # Shared utilities (avatar builder)
└── widgets/
    ├── quit_button.dart      # Quit PK battle button
    ├── stop_button.dart      # Stop PK battle button
    ├── request_widget.dart   # Send PK requests widget
    ├── requesting_id.dart    # Display request ID
    ├── requesting_list.dart  # List pending requests
    └── mute_button.dart      # Mute controls for PK users
```

## How to Use

### For Hosts (Starting PK Battles)

1. **Start a live stream** as a host
2. **Enter Host ID** in the PK request widget (bottom right)
3. **Optional:** Enable "Auto Accept" checkbox for automatic acceptance
4. **Tap "Request"** to send PK battle invitation
5. **Monitor Status** in the requesting list (bottom left)
6. **Control PK** using Stop/Quit buttons (right side)

### For Hosts (Receiving PK Battles)

1. **Receive notification** when another host sends a request
2. **Accept or reject** the incoming PK battle request
3. **Participate** in the PK battle with split screen layout
4. **Use mute controls** to manage audio of PK participants
5. **End PK** using Stop or Quit buttons

### UI Controls Location

```
Screen Layout:
┌─────────────────────────────┐
│                             │
│  Request ID (top-left)      │
│                             │
│                             │
│                             │
│  Requesting List            │
│  (bottom-left)              │
│                             │
└─────────────────────────────┘
                              │
                    ┌─────────┤
                    │ Quit    │
                    ├─────────┤
                    │ Stop    │
                    ├─────────┤
                    │ Request │
                    └─────────┘
```

## Technical Implementation

### State Management
- `liveStateNotifier`: Tracks live streaming state
- `requestIDNotifier`: Current PK request ID
- `requestingHostsMapRequestIDNotifier`: Map of pending requests

### Event Handling
Complete event coverage including:
- Incoming/outgoing request events
- PK battle start/end events
- User online/offline events
- Error handling and timeouts

### Custom Layouts
- **Grid Layout**: Supports 2, 4, 6, 9 participants
- **Custom Builders**: Foreground, top, and bottom overlays
- **Resolution**: 1080x960 optimized for mobile

## Integration Notes

### Main Implementation
The PK battles are integrated into `real_zego_uikit_simple.dart`:
- Host configuration includes PK surface and controls
- Audience configuration supports PK viewing
- Custom foreground builder shows participant status
- Event system manages PK state changes

### Dependencies Used
- `zego_uikit_prebuilt_live_streaming`: Core UIKit
- `zego_uikit_signaling_plugin`: Required for PK functionality
- `cached_network_image`: Custom avatar images
- `flutter/cupertino`: Native iOS-style dialogs

## Troubleshooting

### Common Issues

1. **PK Feature Not Available**
   - Contact ZEGOCLOUD Technical Support
   - Ensure proper app credentials
   - Verify signaling plugin is enabled

2. **Request Not Working**
   - Check host ID format (numbers, letters, underscores only)
   - Ensure both hosts are in live streaming state
   - Verify network connectivity

3. **UI Not Showing**
   - Confirm host role (PK controls only for hosts)
   - Check live streaming state (not idle)
   - Verify widget imports

### Debug Information
All PK events are logged with `debugPrint()` for troubleshooting:
- Request sent/received events
- Accept/reject notifications
- Error messages and codes
- State change notifications

## Official Documentation

- [PK Battles Guide](https://docs.zegocloud.com/article/15580)
- [Co-hosting Prerequisites](https://docs.zegocloud.com/article/14882)
- [Live Streaming UIKit](https://docs.zegocloud.com/article/14846)

## Support

For issues with PK battles:
1. Check this implementation against the official example
2. Contact ZEGOCLOUD Technical Support for feature enablement
3. Review the official documentation links above
