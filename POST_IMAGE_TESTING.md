# Post Image Testing Guide

## What Was Fixed

### Issues Resolved:
1. **Empty State Handling** - Home, Reels, Explore, and Profile screens now show proper messages when empty instead of loading indicators
2. **Error Handling** - Post creation now shows success/error messages
3. **Image Display** - Posts correctly handle both local file paths and network URLs
4. **Data Reload** - Fixed infinite reload loops in ValueListenableBuilder

## How to Test Post Images

### Step 1: Create an Account
1. Launch the app
2. Tap "Sign Up"
3. Fill in:
   - Email (e.g., `test@example.com`)
   - Username (e.g., `testuser`)
   - Password (must match confirm password)
   - Bio (e.g., `Testing user`)
   - Profile picture (optional)
4. Tap "Sign Up"

### Step 2: Create Your First Post
1. After login, you'll see the home screen
2. Tap the **Camera** icon in the bottom navigation bar (3rd icon)
3. Choose "Post" option
4. Select an image from your gallery
5. Add a caption and location (optional)
6. Tap "Share" in the top right
7. You should see a green success message: "Post shared successfully!"

### Step 3: View Your Post
1. Navigate to the **Home** tab (house icon)
2. Your post should appear with:
   - Your profile picture
   - Username
   - Location
   - The image you uploaded
   - Caption below the image
   - Like and comment buttons

### Step 4: Check Other Screens
- **Explore Tab** - Your post should appear in the grid
- **Profile Tab** - Your post should appear in your profile grid
- **Like/Comment** - Try liking and commenting on your post

## Troubleshooting

### Post Not Showing Up?

**Check 1: Is the post created?**
- Look for the green success message after tapping "Share"
- If you see a red error message, check the error details

**Check 2: Reload the screen**
- Navigate away and come back to the home screen
- The ValueListenableBuilder should auto-reload

**Check 3: Check the image path**
- Post images are saved locally to: `Application Documents/post/{userId}/{uniqueId}.{extension}`
- Make sure the device has storage permissions

### Image Not Displaying?

**Issue:** Image shows as grey box
- The file path may be invalid
- Check that the file exists at the saved location

**Issue:** Image shows amber error box
- The image file couldn't be loaded
- Check file permissions

### Common Errors

**"User not authenticated"**
- You need to be logged in to create posts
- Go to login/signup screen

**"Failed to share post"**
- Check the full error message in the snackbar
- Ensure you have storage permissions
- Make sure an image is selected

## Data Storage Locations

### User Data:
- **Credentials**: SharedPreferences → `users_data` key
- **Session**: SharedPreferences → `current_user_id` key

### Posts:
- **Database**: Hive → `posts` box
- **Images**: `{AppDocuments}/post/{userId}/{imageId}.{ext}`

### Structure of a Post:
```dart
{
  'postId': 'unique-id',
  'postImage': '/path/to/image.jpg',  // Local file path
  'username': 'testuser',
  'profileImage': '/path/to/profile.jpg',
  'caption': 'My caption',
  'location': 'My location',
  'uid': 'user-id',
  'like': [],  // Array of user IDs who liked
  'time': '2025-11-01T10:00:00.000Z'  // ISO8601 format
}
```

## Expected Flow

1. **Pick Image** → Image picker opens
2. **Select Image** → AddPostTextScreen opens with preview
3. **Add Details** → Enter caption and location
4. **Tap Share** → 
   - Upload starts (loading indicator)
   - Image saved to local storage
   - Post saved to Hive database
   - Success message shown
   - Returns to home screen
5. **View Post** → Post appears in feed with image

## Verification Checklist

- [ ] Can create account
- [ ] Can login with created account
- [ ] Can select image from gallery
- [ ] Can see image preview before posting
- [ ] Can add caption and location
- [ ] See success message after posting
- [ ] Post appears in home feed
- [ ] Image loads correctly in post
- [ ] Can like the post
- [ ] Can comment on the post
- [ ] Post appears in explore tab
- [ ] Post appears in profile tab

## Hot Reload After Changes

If you make code changes:
```bash
# In the terminal where flutter run is active:
# Press 'r' for hot reload
# Press 'R' for hot restart (recommended after database changes)
```

## Reset App Data

To start fresh (clear all local data):
1. Uninstall the app completely
2. Reinstall and run again
3. All local data will be cleared

---

**Note:** This app now stores everything locally. No internet connection is required, but data won't sync between devices.
