# RQ Dashboard macOS App

A native macOS desktop application for monitoring Redis Queue (RQ) job queues in real-time.

## Features

- **Real-time Queue Monitoring** - View all job queues and their status
- **Job Status Breakdown** - See counts for queued, running, finished, and failed jobs
- **Auto-refresh** - Configurable polling interval (1-10 seconds)
- **Connection Management** - Test connectivity and configure RQ Dashboard URL
- **Native macOS UI** - Clean, native SwiftUI interface

## Requirements

- macOS 12.0 or later
- Xcode 14.0 or later
- Running RQ Dashboard instance (`http://localhost:9181` by default)

## Installation

### Option 1: Build from Xcode

1. Clone this repository
2. Open `RQDashboardApp.xcodeproj` in Xcode
3. Product → Build (⌘B)
4. Product → Run (⌘R)

### Option 2: Build and Archive

1. In Xcode, select Product → Archive
2. Export as an app
3. Move to Applications folder

## Configuration

### Default Settings
- **RQ Dashboard URL**: `http://localhost:9181`
- **Refresh Interval**: 2 seconds

### Changing Settings
1. Click the gear icon in the top-right
2. Enter your RQ Dashboard URL
3. Adjust refresh interval (1-10 seconds)
4. Click "Test Connection" to verify
5. Click "Save"

## API Requirements

The app requires RQ Dashboard's `/api/queues` endpoint to be available. This endpoint returns queue data in the following format:

```json
{
  "queues": [
    {
      "name": "default",
      "count": 42,
      "job_counts": {
        "queued": 10,
        "started": 3,
        "finished": 20,
        "failed": 2,
        "scheduled": 5,
        "deferred": 1,
        "canceled": 1
      }
    }
  ]
}
```

## Troubleshooting

### Cannot Connect to RQ Dashboard
- Verify RQ Dashboard is running: `rq-dashboard -p 9181`
- Check the URL in Settings
- Ensure the URL is accessible from your machine
- Check firewall settings

### No Queues Appearing
- Verify you have queues created in RQ
- Check that jobs exist in your queues
- Try manually refreshing with the refresh button

## Architecture

- **RQDashboardService** - Handles API communication and polling
- **ContentView** - Main dashboard UI
- **QueueCardView** - Individual queue display component
- **SettingsView** - Configuration panel
- **Models** - Data structures for API responses

## Future Enhancements

- [ ] Job detail view
- [ ] Job filtering and search
- [ ] Worker status monitoring
- [ ] Job actions (requeue, delete)
- [ ] Dark mode support
- [ ] Notification alerts for failed jobs
- [ ] Multi-instance support

## License

MIT License - feel free to use and modify
