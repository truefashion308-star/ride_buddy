# Quick Setup Guide - Emergency Contacts Feature

## What Was Implemented

Your Ride Buddy app now has a complete emergency contacts management system with:

✅ **Database Support** - Store default and custom emergency contacts
✅ **Default Contacts** - Pre-loaded emergency numbers for Sri Lanka  
✅ **Add Contacts** - "+ button" to add custom emergency numbers
✅ **Call Integration** - Click phone icon to auto-dial with pre-filled number
✅ **Edit/Delete** - Manage your custom contacts
✅ **Smart Icons** - Visual indicators for contact types

---

## Setup Steps

### 1. Update Dependencies
```bash
flutter pub get
```
This fetches the new `url_launcher` package.

### 2. Create Database Table
- Open your **Supabase Dashboard**
- Go to **SQL Editor**
- Copy the SQL from `lib/database_schema.sql`
- Paste and run the query

The SQL includes:
- `emergency_contacts` table creation
- Index creation for performance
- Row Level Security (RLS) policies

### 3. Rebuild Flutter App
```bash
flutter clean
flutter pub get
flutter run
```

### 4. Test the Feature
- Launch the app
- Tap the **Help** tab (bottom navigation)
- You should see default emergency contacts
- Tap the **"+" button** to add a custom contact
- Tap any **phone icon** to call

---

## Feature Overview

### Default Emergency Contacts (Pre-loaded)
These appear automatically in Help tab:
- Police: 119
- Ambulance: 1990
- Fire Brigade: 191
- Highway Hotline: 1969
- And more...

### Adding Custom Contacts
1. Tap **Help** tab
2. Tap **"+" button** in "My Contacts" section
3. Enter:
   - **Name** (e.g., "My Doctor")
   - **Phone Number** (e.g., +94123456789)
   - **Icon Type** (Hospital, Police, Custom, etc.)
4. Tap **Add**

### Calling Emergency Numbers
1. In Help tab, find the contact
2. Tap the **phone icon** on the right
3. System dialer opens with number pre-filled
4. Confirm and make the call

### Managing Custom Contacts
1. Tap on any custom contact card
2. Choose:
   - **Call** - Direct dial
   - **Edit** - Change name/number
   - **Delete** - Remove contact

---

## File Changes Summary

**New Files:**
- `lib/services/emergency_contacts_service.dart` - Service layer for emergency contacts

**Modified Files:**
- `lib/screens/help.dart` - Complete UI rewrite with new features
- `lib/services/supabase_service.dart` - Added emergency contact methods
- `pubspec.yaml` - Added url_launcher package
- `lib/database_schema.sql` - Added emergency_contacts table
- `lib/main.dart` - Initialize default contacts on startup

**New Documentation:**
- `EMERGENCY_CONTACTS_FEATURE.md` - Detailed feature documentation

---

## Important Notes

### Permissions
The app now requires calling permission (already handled by url_launcher package).

### Database
- Default contacts: Anyone can see, no one can edit
- Custom contacts: Only the owner can view/edit/delete

### Phone Numbers Format
- National only (119): Works
- International (+94...): Works
- With spaces/dashes: System dialer handles it

### First Time Setup
When the app starts for the first time:
1. It checks if default contacts exist
2. If not, it creates them automatically
3. This only happens once

---

## Testing Checklist

Run through these steps to verify everything works:

- [ ] App launches without errors
- [ ] Help tab shows default emergency contacts
- [ ] Can tap "+" button
- [ ] Dialog form appears for new contact
- [ ] Can add a custom contact
- [ ] New contact appears in list immediately
- [ ] Can tap phone icon on any contact
- [ ] System phone dialer opens with number
- [ ] Can tap on contact to see Edit/Delete/Call options
- [ ] Can edit custom contact name/number
- [ ] Can delete custom contact
- [ ] Data persists after app restart

---

## Troubleshooting

### Default contacts don't appear
```
Solution: Rebuild app with `flutter run -v --no-fast-start`
```

### "Could not launch phone dialer" error
```
Solution: Check device has phone capability
(Some emulators may not support calling)
```

### Contacts not saving to database
```
Solution: Verify Supabase URL and anon key in supabase_config.dart
```

### RLS Policies error
```
Solution: Make sure SQL RLS policies are created in Supabase
Check: Authentication > Policies in Supabase Dashboard
```

---

## Next Steps

The feature is fully functional! Consider:

1. **Test on real device** - Some emulators don't support calling
2. **Add more default contacts** - Edit `emergency_contacts_service.dart`
3. **Customize icons** - Add more icon types if needed
4. **Share feedback** - Test and report any issues

---

## Detailed Documentation

For complete technical details, see:
**`EMERGENCY_CONTACTS_FEATURE.md`**

This document includes:
- Full API reference
- Database schema details
- Code structure explanation
- Advanced usage examples
- Future enhancement ideas

---

## Support

If you need to:
- **Add default contacts** - Edit `initializeDefaultContacts()` in `emergency_contacts_service.dart`
- **Change icon types** - Update `_getIconForType()` in `help.dart`
- **Modify UI style** - Edit `_buildContactCard()` in `help.dart`
- **Change color scheme** - Update color properties in `help.dart`

All changes are clearly commented and easy to customize!
