# Emergency Contacts Feature Implementation

## Overview
This feature allows users to:
- View default emergency contacts for Sri Lanka
- Add custom emergency contacts
- Edit and delete custom contacts
- Call emergency numbers directly from the app (auto-dialing with number pre-filled)
- Pin/unpin important contacts
- See contact information with appropriate icons

## Database Changes

### New Table: `emergency_contacts`
A new table has been created to store both default and custom emergency contacts.

**Fields:**
- `id` (UUID): Primary key
- `user_id` (UUID, nullable): Foreign key to profiles table (NULL for default contacts)
- `contact_name` (TEXT): Name of the contact
- `phone_number` (TEXT): Phone number to call
- `icon_type` (TEXT): Icon type ('phone', 'hospital', 'police', 'fire', 'ambulance', 'car', 'bloodtype', 'gas', 'custom')
- `is_default` (BOOLEAN): true for pre-loaded contacts, false for user-added contacts
- `is_pinned` (BOOLEAN): true if user has pinned this contact
- `created_at` (TIMESTAMP): Creation timestamp
- `updated_at` (TIMESTAMP): Last update timestamp

### RLS Policies
Four policies have been added:
1. **View Policy**: Users can see default contacts and their own custom contacts
2. **Insert Policy**: Users can add their own custom contacts
3. **Update Policy**: Users can update their own contacts
4. **Delete Policy**: Users can delete their own contacts

## Supabase Setup Instructions

### Step 1: Run the SQL Migrations
Go to your Supabase project dashboard and open the SQL Editor. Copy and paste the SQL from the `lib/database_schema.sql` file. The relevant sections are:

1. Emergency Contacts table definition
2. Index creation for better performance
3. RLS policy definitions

### Step 2: Verify in Supabase
- Go to **Authentication** -> **Policies** 
- Verify that all emergency_contacts policies are created
- Check the emergency_contacts table in the database

## Code Structure

### New Files/Modifications:

1. **`lib/services/emergency_contacts_service.dart`** (NEW)
   - Centralized service for managing emergency contacts
   - Handles initialization of default contacts
   - CRUD operations for contacts

2. **`lib/services/supabase_service.dart`** (MODIFIED)
   - Added methods:
     - `addEmergencyContact()`
     - `getEmergencyContacts()`
     - `updateEmergencyContact()`
     - `deleteEmergencyContact()`
     - `togglePinEmergencyContact()`

3. **`lib/screens/help.dart`** (COMPLETELY REWRITTEN)
   - StatefulWidget instead of StatelessWidget
   - Displays default and custom contacts
   - Add contact button with dialog form
   - Edit/delete functionality
   - Direct calling via phone dialer
   - Contact icons based on type

4. **`pubspec.yaml`** (MODIFIED)
   - Added `url_launcher: ^6.2.0` package for making phone calls

5. **`lib/database_schema.sql`** (MODIFIED)
   - Added emergency_contacts table definition
   - Added corresponding indexes and RLS policies

6. **`lib/main.dart`** (MODIFIED)
   - Imports EmergencyContactsService
   - Calls `initializeDefaultContacts()` during app startup

## Features Implemented

### 1. View Default Emergency Contacts
- Pre-loaded contacts for Sri Lanka
- Organized with clear labeling
- Appropriate icons for each contact type

### 2. Add Custom Contacts
- "+" button to add new contacts
- Dialog form with:
  - Contact name input
  - Phone number input
  - Icon type selector (9 types)
- Validates input before saving
- Shows success/error messages

### 3. Call Functionality
- Click phone icon to initiate call
- Uses `url_launcher` package
- Phone number pre-filled in system dialer
- Works on both Android and iOS

### 4. Edit Contacts
- Update contact name and phone number
- Access via "Edit" option in contact menu
- Only available for custom contacts

### 5. Delete Contacts
- Remove custom contacts with confirmation dialog
- Only available for custom contacts
- Default contacts cannot be deleted

### 6. Contact Card Design
- Shows contact name in bold
- Shows phone number below name
- Icon indicates contact type
- Phone icon for calling
- Tap card to see options

## Usage

### For Users:

1. **View Emergency Contacts**:
   - Tap Help tab in bottom navigation
   - See default emergency contacts

2. **Add Custom Contact**:
   - Tap "+" button in "My Contacts" section
   - Fill in name, number, and select icon type
   - Tap "Add"

3. **Call Emergency Number**:
   - Tap the phone icon on any contact card
   - System dialer opens with number pre-filled
   - Confirm call

4. **Edit Contact**:
   - Tap contact card
   - Tap "Edit"
   - Update name/number
   - Tap "Update"

5. **Delete Contact**:
   - Tap contact card
   - Tap "Delete"
   - Confirm deletion

### For Developers:

#### Initialize Default Contacts
The app automatically initializes default contacts on first run. If needed to reinitialize:
```dart
final service = EmergencyContactsService();
await service.initializeDefaultContacts();
```

#### Add Contact Programmatically
```dart
final service = EmergencyContactsService();
await service.addCustomContact(
  userId: userId,
  contactName: 'My Contact',
  phoneNumber: '+94xxxxxxxxx',
  iconType: 'phone',
);
```

#### Get All Contacts
```dart
final contacts = await service.getUserEmergencyContacts(userId);
```

## Default Emergency Contacts (Pre-loaded)

1. Police Emergency - 119
2. Ambulance/Medical Emergency - 1990
3. Fire Brigade (Colombo) - 191
4. Highway Emergency Hotline - 1969
5. National Road Rescue - +94112360360
6. Colombo General Hospital - +94112681111
7. Asiri Central Hospital - +94115240800
8. National Blood Bank - +94112696905
9. Ceylon Petroleum Corporation - +94114715000
10. Department of Motor Traffic - +94112388888

## Android Permissions

The `url_launcher` package requires the following permission in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CALL_PHONE" />
```

This is typically automatically added by the package.

## iOS Configuration

The `url_launcher` package works with iOS system dialer automatically. No additional configuration needed.

## Error Handling

- Invalid phone numbers: System dialer validation
- Network errors: Try-catch blocks with user feedback
- Database errors: User-friendly error messages via SnackBars
- Missing data: Graceful fallbacks with "No contacts" messaging

## Testing Checklist

- [ ] App launches and initializes default contacts
- [ ] Default contacts display in Help tab
- [ ] User can add new contact
- [ ] New contact appears in list immediately
- [ ] Clicking phone icon opens dialer with pre-filled number
- [ ] User can edit contact name and number
- [ ] User can delete custom contact with confirmation
- [ ] Cannot edit/delete default contacts
- [ ] Contacts persist after app restart
- [ ] Icons display correctly for each contact type
- [ ] Works on both Android and iOS devices

## Future Enhancements

1. Search functionality for contacts
2. Favorites/pinning feature
3. Contact groups (Medical, Roadside, etc.)
4. SMS option in addition to calls
5. Emergency contact sharing between users
6. Contact backup/restore
7. Offline access to default contacts
8. Contact birthday reminders
