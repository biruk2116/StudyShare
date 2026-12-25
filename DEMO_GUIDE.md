# StudyShare — Live Demo Guide

StudyShare is a **student-only, department-isolated academic resource-sharing platform** built with Flutter. Students can only browse, search, preview, download, and upload materials belonging to their own university and department. Administrators moderate pending uploads and manage departments separately.

---

## Demo Accounts

All student demo accounts belong to **Addis Ababa University**.

| Role | Name | Email | Password | Department | Year / Semester | Student ID |
| --- | --- | --- | --- | --- | --- | --- |
| **Administrator** | StudyShare Admin | `admin@studyshare.demo` | `AdminDemo123` | Administration | Staff | `admin-1` |
| **CS Student** | Amina Hassan | `cs.student@studyshare.demo` | `StudentDemo123` | Computer Science | 4th Year, Semester 1 | `CS-2026-001` |
| **IT Student** | Bereket Tadesse | `it.student@studyshare.demo` | `StudentDemo123` | Information Technology | 3rd Year, Semester 1 | `IT-2026-002` |
| **SE Student** | Sara Mekonnen | `se.student@studyshare.demo` | `StudentDemo123` | Software Engineering | 2nd Year, Semester 2 | `SE-2026-003` |

> Public registration is **exclusively for students** and always assigns `UserRole.student`. Administrators cannot register through the sign-up screen.

---

## Pre-Seeded Department Materials

- **Computer Science** (5 approved + 1 pending):
  - `CS201_DSA_Lecture_Notes.txt` (Lecture Notes, readable full text)
  - `CS301_Final_Exam_2025.pdf` (Exams)
  - `CS305_OS_Scheduling_Slides.pptx` (Slides)
  - `CS401_Assignment_1_Parsing.txt` (Assignments, readable full text)
  - `CS404_AI_Revision_Guide.pdf` (Study Guides)
  - `CS105_Graph_Theory_Set.txt` (*Pending*, owned by `CS-2026-001`)
- **Information Technology** (4 approved):
  - `IT301_Network_Admin_Notes.txt` (Lecture Notes, readable full text)
  - `IT304_Database_Security_Midterm.pdf` (Exams)
  - `IT310_Cloud_Virtualization.pptx` (Slides)
  - `IT208_Risk_Register_Assignment.txt` (Assignments, readable full text)
- **Software Engineering** (4 approved):
  - `SE204_Architecture_Patterns.txt` (Lecture Notes, readable full text)
  - `SE302_Testing_QA_Final_2025.pdf` (Exams)
  - `SE201_Agile_Requirements.pptx` (Slides)
  - `SE210_DevOps_GitFlow_Guide.txt` (Study Guides, readable full text)

---

## 11-Step Live Demonstration Script

1. **Register a new Computer Science student**
   - Tap **Create Account** on the login screen.
   - Fill: Full Name, University (`Addis Ababa University`), Department (`Computer Science`), Academic Year (`4th Year`), Semester (`Semester 1`), Email, Password (`8+ chars, 1 uppercase, 1 digit`), Confirm Password.
   - Accept Terms and tap **Create Student Account**.
   - *Expected*: Student account is created with `STUDENT` role; no admin/lecturer option exists.

2. **Log in and show the department-based dashboard**
   - Sign in with the new CS student credentials.
   - *Expected*: Dashboard displays **Computer Science Department**, `Welcome, <FirstName>`, `4th Year • Semester 1`, CS library counts, Recent CS materials, Department examinations, Department lecture notes, Department assignments, and Popular CS materials. No IT or SE resources appear.

3. **Search and preview Computer Science materials**
   - Open **Explore** (`CS Library`), search `"Algorithms"`, open `Data Structures & Algorithms — Complete Lecture Notes`.
   - Tap **Preview** to display the actual readable `.txt` content.
   - Tap **Download** to export/save a copy and increment the download counter.

4. **Upload a new document**
   - Tap **Upload** in the bottom navigation bar.
   - Observe the **Assigned Automatically from Student Profile** card (University, Department, Year, Semester, Name, Student ID are locked and read-only).
   - Pick a `.pdf`, `.pptx`, `.docx`, or `.txt` file, enter Title, Course, Category, optional Description, and tap **Submit for Review**.

5. **Show pending approval status**
   - After submission, the app navigates to **My Uploads** showing the new document with a **Pending** badge.
   - *Expected*: Other CS students cannot see this pending document yet.

6. **Log in as Administrator**
   - Open **Profile** → **Sign Out** (confirm), then sign in with `admin@studyshare.demo` / `AdminDemo123`.
   - *Expected*: Dashboard displays **Moderation Dashboard** and pending review count.

7. **Approve the document**
   - Open **Review** tab (or **Review Queue**).
   - Review the newly uploaded CS document and tap **Approve**.
   - *Expected*: Queue refreshes immediately. If no pending documents remain, **All Caught Up** is displayed.

8. **Return to the student account**
   - Sign out of Admin and sign back in with the CS student account.

9. **Display the newly approved document**
   - Check **My Uploads** (status is now **Approved**), **Alerts** (approval notification), and **Explore / Home** (document now appears publicly inside Computer Science).

10. **Log in as an Information Technology student**
    - Sign out and sign in with `it.student@studyshare.demo` / `StudentDemo123`.

11. **Demonstrate strict department isolation**
    - Dashboard shows **Information Technology Department** with only IT materials (`IT301`, `IT304`, `IT310`, `IT208`).
    - Search for the CS document title in **Explore**.
    - *Expected*: `0 resources found`. CS documents are inaccessible across Dashboard, Explore, Search, Details, Downloads, Saved, and Notifications.

---

## Build & Verification

```bash
flutter analyze --no-pub
flutter test --no-pub
flutter build apk --release
```

### Release APK Location

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Verification Results

- `dart format lib test` — formatted 21 files cleanly (0 changes on final check of `test/widget_test.dart`).
- `flutter analyze --no-pub` — `No issues found!`
- `flutter test --no-pub` — **5/5 passed** (`All tests passed!`, 0 warnings, 0 overflows):
  - `student-only registration screen renders all required fields`
  - `department access, upload ownership, pending privacy, persistence, and admin RBAC are enforced in data layer`
  - `full 11-step live demo flow: CS dashboard, upload, pending, admin approve, IT isolation`
  - `admin moderation queue approves pending CS upload and reaches All Caught Up at 320x640`
  - `tablet layout, dark mode, and 1.3x text scaling render without overflow`
- `flutter build apk --release` — succeeded: `build/app/outputs/flutter-apk/app-release.apk` (`51.6MB`, built in 585.8s).

> **Note:** Storage is local on-device via `FlutterSecureStorage` (no remote backend server or email password reset). Readable `.txt` files display full text previews; binary PDF/PPTX/DOCX files display honest metadata/outline previews and download the stored bytes. Gradle printed a non-fatal notice that `file_picker` still applies the legacy Kotlin Gradle Plugin and `source/target value 8` is deprecated in newer JDKs.
