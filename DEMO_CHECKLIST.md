# StudyShare — Live Demo Checklist

## Pre-Demo Setup
- [ ] Release APK installed on Android device/emulator (`build/app/outputs/flutter-apk/app-release.apk`)
- [ ] Sample `.pdf` or `.txt` file ready on device for live upload test
- [ ] Demo credentials verified:
  - Admin: `admin@studyshare.demo` / `AdminDemo123`
  - CS Student: `cs.student@studyshare.demo` / `StudentDemo123`
  - IT Student: `it.student@studyshare.demo` / `StudentDemo123`
  - SE Student: `se.student@studyshare.demo` / `StudentDemo123`

## Feature & Security Verification
- [x] Public registration screen shows **Student Registration** only (no lecturer or admin option) *(verified by widget test)*
- [x] Registration collects Full Name, University, Department, Academic Year, Semester, Email, Password, Confirm Password *(verified by widget test)*
- [x] Student dashboard displays actual University, Department, Year, and Semester *(verified by widget test)*
- [x] Department-based access isolates CS, IT, and SE materials across Home, Explore, Search, Details, Downloads, Saved, and Alerts *(verified by data-layer & widget tests)*
- [x] Upload screen automatically assigns University, Department, Uploader Name, Student ID, Academic Year, Semester, and Upload Date *(verified by data-layer & widget tests)*
- [x] New uploads start with **Pending** status and are invisible to other students *(verified by data-layer & widget tests)*
- [x] Admin can review, approve, reject (with required reason), and manage departments *(verified by data-layer & widget tests)*
- [x] Approved documents immediately appear in their assigned department only *(verified by data-layer & widget tests)*
- [x] Moderation queue shows **All Caught Up** when no pending submissions remain *(verified at `320x640`)*
- [x] Preview displays actual readable text for `.txt` files and honest metadata/outline for binary files *(verified by widget test for `.txt` preview)*
- [x] Download increments counter and invokes platform save / export *(verified with mock `FilePicker` in widget test)*
- [ ] Android system back button closes Details → Secondary views → returns to Home before exiting *(implementations using `PopScope`; verify on physical Android device)*
- [ ] Offline `Plus Jakarta Sans` font renders with zero network required *(bundled in `assets/fonts/`; verify visually on device in airplane mode)*
- [x] Light and Dark modes render legibly in **Profile → Appearance** *(verified dark mode + `1.3x` text scale at `768x1024` with zero overflows)*

## Live Presentation Sequence
- [ ] 1. Register new Computer Science student
- [ ] 2. Log in and display Computer Science Department dashboard
- [ ] 3. Search and preview Computer Science materials
- [ ] 4. Upload a new Computer Science document
- [ ] 5. Confirm Pending status in My Uploads
- [ ] 6. Log in as Administrator
- [ ] 7. Approve the document in Review Queue
- [ ] 8. Return to CS student account
- [ ] 9. Verify document is now Approved and visible in CS library
- [ ] 10. Log in as Information Technology student
- [ ] 11. Confirm CS document is not visible or accessible
