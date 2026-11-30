# StudyShare

Flutter demonstration of StudyShare registration, role-aware login, document discovery, local metadata submissions, and an admin approval queue. The existing login and registration design is retained. Accounts, session IDs, password SHA-256 digests, and document metadata are stored on the device using secure storage. This is a local demo, not a secure multi-user backend: selected file contents are not uploaded and downloads are not served.

## Run

1. Install Flutter and Android Studio with an Android SDK.
2. From this directory run `flutter pub get`.
3. Connect an Android device or start an emulator, then run `flutter run`.

## Demo accounts

| Role | Email | Password |
| --- | --- | --- |
| ADMIN | `admin@studyshare.demo` | `AdminDemo123` |
| STUDENT | `student@studyshare.demo` | `StudentDemo123` |
| LECTURER | `lecturer@studyshare.demo` | `LecturerDemo123` |

New registrations always receive STUDENT access. Use the reset icon on the dashboard to sign out and restore the seeded sample documents (registered users remain on device). The admin dashboard can approve or reject pending metadata submissions. File picker selection is real, but only filename and size are saved in this demo. Password reset email delivery, server-side authorization, user-role administration, file storage, and real downloads require a trusted backend.

Password-reset email delivery is not implemented; connect a `sendPasswordResetEmail` method to a real authentication backend before enabling delivery.

## Checks

- `flutter analyze`
- `flutter test`
