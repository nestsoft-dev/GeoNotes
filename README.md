# GeoNotes

A location-aware notes app built with Flutter that allows users to create notes and automatically tag them with their current location.

## Features

- ✅ Create notes with title and content
- ✅ Automatic location tagging when creating notes
- ✅ View all notes in a list with creation dates
- ✅ View note details including location coordinates
- ✅ Open note location in Google Maps
- ✅ Search notes by title or content
- ✅ Pull-to-refresh to reload notes
- ✅ Calculate distance to note from current location
- ✅ Delete notes
- ✅ Persistent storage using Hive
- ✅ Clean Material Design UI
- ✅ Comprehensive error handling

## Architecture

The app follows **Clean Architecture** principles with clear separation of concerns:

### Project Structure

```
lib/
├── core/
│   ├── providers/       # Riverpod state management
│   ├── repositories/    # Data layer (Hive persistence)
│   └── services/       # Business logic (LocationService)
├── model/              # Data models (Note)
└── screens/            # UI screens
    ├── notes_list_screen.dart
    ├── add_note_screen.dart
    └── note_details_screen.dart
```

### Key Components

1. **Model Layer** (`lib/model/`)
   - `Note`: Data model representing a note with location information

2. **Service Layer** (`lib/core/services/`)
   - `LocationService`: Handles location permissions and fetching current location
   - Properly handles granted, denied, and permanently denied permissions
   - Only requests permission when user tries to create a note

3. **Repository Layer** (`lib/core/repositories/`)
   - `NotesRepository`: Manages data persistence using Hive
   - Provides CRUD operations for notes
   - Handles search functionality

4. **State Management** (`lib/core/providers/`)
   - Uses **Riverpod** for state management
   - `NotesNotifier`: Manages notes list state
   - `filteredNotesProvider`: Provides filtered notes based on search query

5. **UI Layer** (`lib/screens/`)
   - `NotesListScreen`: Displays all notes with pull-to-refresh and search
   - `AddNoteScreen`: Form for creating new notes with location tagging
   - `NoteDetailsScreen`: Shows note details with location and Google Maps integration

## Setup

### Prerequisites

- Flutter SDK (3.10.3 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/nestsoft-dev/GeoNotes.git
cd GeoNotes
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Permissions

### Android

Location permissions are automatically added to `AndroidManifest.xml`:
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`

### iOS

Location permission description is added to `Info.plist`:
- `NSLocationWhenInUseUsageDescription`

**Important**: The app only requests location permission when the user attempts to create a note, not on app launch.

## State Management

The app uses **Flutter Riverpod** for state management:

- `notesProvider`: Manages the list of all notes
- `searchQueryProvider`: Manages the search query state
- `filteredNotesProvider`: Computed provider that filters notes based on search query
- `locationServiceProvider`: Provides LocationService instance
- `notesRepositoryProvider`: Provides NotesRepository instance

## Persistence

The app uses **Hive** for local data persistence. Notes are stored as JSON strings in a Hive box, ensuring data persists across app restarts.

## Error Handling

The app includes comprehensive error handling:

1. **Location Permission Errors**:
   - Handles denied permissions with user-friendly messages
   - Provides option to open app settings for permanently denied permissions
   - Shows clear error dialogs explaining the issue

2. **Location Service Errors**:
   - Handles disabled location services
   - Handles location fetch timeouts
   - Provides informative error messages

3. **Input Validation**:
   - Validates title and content fields
   - Shows validation errors inline

4. **Network Errors** (for Google Maps):
   - Handles cases where Google Maps cannot be opened

## UI/UX Decisions

1. **Material Design 3**: Modern, clean Material Design with Material 3 theming
2. **Empty State**: Friendly empty state when no notes exist
3. **Loading States**: Shows loading indicators during async operations
4. **Pull-to-Refresh**: Allows users to refresh the notes list
5. **Search**: Integrated search functionality with search delegate
6. **Responsive Layout**: Works well on different screen sizes
7. **Error Feedback**: Snackbars and dialogs for user feedback
8. **Distance Calculation**: Shows distance to note from current location (bonus feature)

## Assumptions

1. **Location Accuracy**: The app requests high accuracy location, which may consume more battery but provides better location data
2. **Location Timeout**: Location fetch has a 10-second timeout to prevent indefinite waiting
3. **Note IDs**: Uses timestamp-based IDs for simplicity
4. **Storage**: Uses Hive for persistence, which stores data locally on the device
5. **Maps**: Opens Google Maps in external browser/app (requires internet connection)

## Improvements & Future Enhancements

### Potential Improvements

1. **Offline Maps**: Integrate offline map viewing within the app
2. **Note Categories/Tags**: Allow users to categorize notes
3. **Note Editing**: Add ability to edit existing notes
4. **Location History**: Show location history for a note
5. **Export/Import**: Allow exporting notes as JSON or CSV
6. **Cloud Sync**: Add cloud backup/sync functionality
7. **Rich Text**: Support for rich text formatting in notes
8. **Attachments**: Add support for images or other attachments
9. **Location Accuracy Indicator**: Show accuracy radius for location
10. **Batch Operations**: Allow deleting multiple notes at once
11. **Sorting Options**: Sort by date, distance, title, etc.
12. **Dark Mode**: Enhanced dark mode support
13. **Widgets**: Home screen widget for quick note creation
14. **Notifications**: Reminders based on location proximity

### Code Quality Improvements

1. **Unit Tests**: Add comprehensive unit tests for services and repositories
2. **Widget Tests**: Add widget tests for UI components
3. **Integration Tests**: Add integration tests for user flows
4. **Error Logging**: Integrate error logging service (e.g., Sentry)
5. **Analytics**: Add analytics for user behavior
6. **Code Documentation**: Add more detailed code comments

## Dependencies

- `flutter_riverpod`: State management
- `geolocator`: Location services
- `permission_handler`: Permission management
- `hive` & `hive_flutter`: Local data persistence
- `url_launcher`: Opening Google Maps
- `uuid`: Generating unique IDs (for future use)

## License

This project is created as a demonstration of Flutter development best practices.

## Author

Built as a demonstration project showcasing:
- Clean Architecture
- State Management (Riverpod)
- Permissions Handling
- Async Operations
- Error Handling
- UI/UX Best Practices
