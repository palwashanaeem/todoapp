# Day 1: Introduction to Flutter & Firebase Integration
**Objective:** Learn how to integrate a Flutter app with Firebase and set up a basic Todo App.

1. **Created a Flutter Project**
   ```bash
   flutter create todo_app
Set up Firebase Project

Created a new project in Firebase Console.
Registered Android/iOS apps with package names.
Downloaded google-services.json (Android) or GoogleService-Info.plist (iOS).
Added config files to the Flutter project.
Added Firebase Dependencies

yaml
Copy code
dependencies:
  firebase_core: ^2.20.0
  firebase_auth: ^4.8.0
  cloud_firestore: ^4.9.0
bash
Copy code
flutter pub get
Initialized Firebase

dart
Copy code
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}
Built Basic Todo UI
Created input fields to add todos.
Displayed todos fetched from Firestore.

Outcome:
App successfully connected to Firebase.
Able to create, read, and display todos.

Day 2: Firebase Firestore Collections & User-Specific Data
Objective: Learn Firestore collections, documents, and integrate user authentication.

Steps:
Firestore Basics
Collections: Group of documents (e.g., todos, users).
Documents: Contain fields like title, isCompleted.
Implemented Nested Collections
Created users collection.
Each user has a todos sub-collection.
Integrated Firebase Authentication
Authenticated users with email/password or phone number.
Fetched user-specific todos using UID:

dart
Copy code
FirebaseFirestore.instance
    .collection('users')
    .doc(user.uid)
    .collection('todos')
    .snapshots();
Security Rules

firestore
Copy code
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/todos/{todoId} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
Outcome:
Learned documents, fields, and nested collections.
Displayed todos per user.
Secured data using Firestore rules.

Day 3: Firebase Storage Integration
Objective: Store media files in Firebase Storage and integrate with Todo App.

Steps:
Explored Firebase Storage
Firebase bucket for storing images, videos, files.
Each file has a unique path and downloadable URL.
Implemented Image Upload

dart
Copy code
final storageRef = FirebaseStorage.instance
    .ref()
    .child('todos/${fileName}');
await storageRef.putFile(File(filePath));
String imageUrl = await storageRef.getDownloadURL();
Displayed Images in Todo App

dart
Copy code
Image.network(imageUrl)

Outcome:
Learned file upload and retrieval from Firebase Storage.
Integrated images in todo items.

Day 4: Debugging & GitHub Workflow
Objective: Fix Firebase Storage issues and learn GitHub version control.

Steps:
Debugged Storage Issues
Checked Firebase Storage rules:
firestore
Copy code
service firebase.storage {
  match /b/{bucket}/o {
    match /todos/{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
Verified file paths and dependencies.

GitHub Workflow
bash
Copy code
git init
git add .
git commit -m "Initial Todo app with Firebase"
git remote add origin <repo-url>
git push -u origin main
Outcome:

Successfully saved files to Firebase Storage.
Learned GitHub workflow for version control.

Day 5: OTP Authentication & MVC Refactoring
Objective: Implement OTP authentication and refactor app using MVC architecture.

Steps:
OTP Authentication
dart
Copy code
FirebaseAuth.instance.verifyPhoneNumber(
  phoneNumber: phoneNumber,
  verificationCompleted: (credential) async { ... },
  verificationFailed: (e) { ... },
  codeSent: (verificationId, resendToken) { ... },
  codeAutoRetrievalTimeout: (verificationId) { ... },
);

PhoneAuthProvider.credential(
    verificationId: verificationId,
    smsCode: smsCode
);
Linking OTP with Firestore
After verification, used UID to fetch user-specific todos.
MVC Refactoring
Model: Data structure and Firebase logic.
View: UI components (HomePage, TodoCard, ImagePicker).
Controller: Handles user input and communication.
Service: Firebase interactions (Firestore & Storage).

Pushed Final Code
Updated GitHub repository with clean structure and commits.

Outcome:
Learned secure OTP authentication with timeouts and auto-retrieval.
Implemented MVC structure for maintainable code.
Fully integrated authentication with Firestore.