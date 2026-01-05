
# # import firebase_admin
# # from firebase_admin import credentials, firestore, messaging
# # import time

# # # ==============================
# # # 1️⃣ FIREBASE INITIALIZATION
# # # ==============================
# # cred = credentials.Certificate("serviceAccountKey.json")
# # firebase_admin.initialize_app(cred)

# # db = firestore.client()

# # # User ID to monitor (replace with actual user ID or make it dynamic)
# # USER_ID = "2kiEBjkKxvcSmkFhrP7jyRarhXS2"

# # print("✅ Backend authenticated using Admin SDK")
# # print("👤 Monitoring todos for user:", USER_ID)

# # # ==============================
# # # 2️⃣ GET FCM TOKEN FROM FIRESTORE
# # # ==============================
# # def get_user_fcm_token(user_id):
# #     """Fetch the FCM token for a user from Firestore"""
# #     try:
# #         user_doc = db.collection("users").document(user_id).get()
# #         if user_doc.exists:
# #             token = user_doc.to_dict().get("fcmToken")
# #             if token:
# #                 print(f"✅ FCM Token found for user {user_id}")
# #                 return token
# #             else:
# #                 print(f"⚠️ No FCM token found for user {user_id}")
# #                 return None
# #         else:
# #             print(f"❌ User document does not exist for {user_id}")
# #             return None
# #     except Exception as e:
# #         print(f"❌ Error fetching FCM token: {e}")
# #         return None

# # # ==============================
# # # 3️⃣ NOTIFICATION FUNCTION
# # # ==============================
# # def send_notification(title, body, fcm_token):
# #     """Send FCM notification to the user"""
# #     if not fcm_token:
# #         print("⚠️ Cannot send notification: No FCM token available")
# #         return
    
# #     try:
# #         message = messaging.Message(
# #             notification=messaging.Notification(
# #                 title=title,
# #                 body=body
# #             ),
# #             token=fcm_token
# #         )
# #         response = messaging.send(message)
# #         print(f"🔔 Notification sent successfully: {title}")
# #         print(f"   Message ID: {response}")
# #     except Exception as e:
# #         print(f"❌ Error sending notification: {e}")
# #         # If token is invalid, you might want to remove it from Firestore
# #         if "invalid-registration-token" in str(e) or "not-found" in str(e):
# #             print(f"⚠️ Invalid FCM token, consider refreshing it")

# # # ==============================
# # # 4️⃣ FIRESTORE CHANGE DETECTION
# # # ==============================
# # known_todos = {}

# # print("👀 Listening for Firestore changes...")
# # print("=" * 50)

# # # Get initial FCM token
# # user_fcm_token = get_user_fcm_token(USER_ID)

# # # Refresh token periodically (every 30 iterations = ~2.5 minutes)
# # token_refresh_counter = 0

# # while True:
# #     try:
# #         # Refresh token every 30 iterations
# #         if token_refresh_counter % 30 == 0:
# #             user_fcm_token = get_user_fcm_token(USER_ID)
        
# #         token_refresh_counter += 1
        
# #         # Get todos from Firestore
# #         todos_ref = db.collection("users").document(USER_ID).collection("todos")
# #         docs = todos_ref.stream()

# #         current_todos = {}

# #         for doc in docs:
# #             doc_data = doc.to_dict()
# #             current_todos[doc.id] = doc_data

# #             # 🟢 CREATE - New todo detected
# #             if doc.id not in known_todos:
# #                 task_name = doc_data.get("task", "New Task")
# #                 print(f"🟢 CREATE: {task_name}")
# #                 send_notification(
# #                     "📝 New Todo Created",
# #                     f"Task: {task_name}",
# #                     user_fcm_token
# #                 )

# #             # 🟡 UPDATE - Todo modified
# #             elif known_todos[doc.id] != doc_data:
# #                 task_name = doc_data.get("task", "Task Updated")
                
# #                 # Check what changed
# #                 old_completed = known_todos[doc.id].get("completed", False)
# #                 new_completed = doc_data.get("completed", False)
                
# #                 if old_completed != new_completed:
# #                     status = "✅ Completed" if new_completed else "⏳ Reopened"
# #                     print(f"🟡 UPDATE: {task_name} - {status}")
# #                     send_notification(
# #                         "📋 Todo Status Changed",
# #                         f"{task_name} - {status}",
# #                         user_fcm_token
# #                     )
# #                 else:
# #                     print(f"🟡 UPDATE: {task_name}")
# #                     send_notification(
# #                         "✏️ Todo Updated",
# #                         f"Task: {task_name}",
# #                         user_fcm_token
# #                     )

# #         # 🔴 DELETE - Todo removed
# #         deleted = set(known_todos.keys()) - set(current_todos.keys())
# #         for deleted_id in deleted:
# #             deleted_task = known_todos[deleted_id].get("task", "Unknown Task")
# #             print(f"🔴 DELETE: {deleted_task}")
# #             send_notification(
# #                 "🗑️ Todo Deleted",
# #                 f"Removed: {deleted_task}",
# #                 user_fcm_token
# #             )

# #         # Update known todos
# #         known_todos = current_todos
        
# #     except Exception as e:
# #         print(f"❌ Error in main loop: {e}")
    
# #     # Wait 5 seconds before next check
# #     time.sleep(5)


# import firebase_admin
# from firebase_admin import credentials, firestore, messaging
# import time

# # ==============================
# # 1️⃣ FIREBASE INITIALIZATION
# # ==============================
# try:
#     cred = credentials.Certificate("serviceAccountKey.json")
#     firebase_admin.initialize_app(cred)
#     print("✅ Firebase Admin SDK initialized successfully")
# except Exception as e:
#     print(f"❌ CRITICAL: Failed to initialize Firebase: {e}")
#     print("   → Check if serviceAccountKey.json exists and is valid")
#     exit(1)

# db = firestore.client()

# # User ID to monitor
# USER_ID = "2kiEBjkKxvcSmkFhrP7jyRarhXS2"

# print("=" * 60)
# print("🔍 DIAGNOSTIC MODE - Checking FCM Setup")
# print("=" * 60)

# # ==============================
# # 2️⃣ VERIFY USER DOCUMENT EXISTS
# # ==============================
# def verify_user_document():
#     """Check if user document exists in Firestore"""
#     print("\n📋 Step 1: Checking user document...")
#     try:
#         user_doc = db.collection("users").document(USER_ID).get()
#         if user_doc.exists:
#             print(f"   ✅ User document exists")
#             user_data = user_doc.to_dict()
#             print(f"   📄 Available fields: {list(user_data.keys())}")
#             return user_data
#         else:
#             print(f"   ❌ User document NOT FOUND")
#             print(f"   → Create document at: users/{USER_ID}")
#             return None
#     except Exception as e:
#         print(f"   ❌ Error accessing Firestore: {e}")
#         return None

# # ==============================
# # 3️⃣ GET FCM TOKEN
# # ==============================
# def get_user_fcm_token(user_data):
#     """Extract FCM token from user data"""
#     print("\n🔑 Step 2: Checking FCM token...")
    
#     if not user_data:
#         print("   ❌ No user data available")
#         return None
    
#     # Try different possible field names
#     possible_fields = ["fcmToken", "fcm_token", "FCMToken", "deviceToken", "token"]
    
#     for field in possible_fields:
#         if field in user_data:
#             token = user_data[field]
#             print(f"   ✅ Found token in field: '{field}'")
#             print(f"   🔑 Token: {token[:50]}..." if len(token) > 50 else f"   🔑 Token: {token}")
#             return token
    
#     print(f"   ❌ No FCM token found. Checked fields: {possible_fields}")
#     print(f"   → Your app needs to save the FCM token to Firestore")
#     return None

# # ==============================
# # 4️⃣ TEST NOTIFICATION SENDING
# # ==============================
# def test_send_notification(fcm_token):
#     """Test sending a notification"""
#     print("\n📨 Step 3: Testing notification send...")
    
#     if not fcm_token:
#         print("   ⚠️ Skipping: No FCM token available")
#         print("\n   🔧 TO FIX:")
#         print("   1. Make sure your mobile app requests notification permission")
#         print("   2. Generate FCM token in your app")
#         print("   3. Save it to Firestore: users/{}/fcmToken".format(USER_ID))
#         return False
    
#     try:
#         message = messaging.Message(
#             notification=messaging.Notification(
#                 title="🧪 Test Notification",
#                 body="If you see this, FCM is working!"
#             ),
#             token=fcm_token
#         )
        
#         response = messaging.send(message)
#         print(f"   ✅ Notification sent successfully!")
#         print(f"   📬 Message ID: {response}")
#         return True
        
#     except messaging.UnregisteredError:
#         print(f"   ❌ ERROR: Token is unregistered/expired")
#         print(f"   → Regenerate FCM token in your app")
#         return False
        
#     except messaging.InvalidArgumentError as e:
#         print(f"   ❌ ERROR: Invalid token format")
#         print(f"   → Details: {e}")
#         return False
        
#     except Exception as e:
#         error_msg = str(e)
#         print(f"   ❌ ERROR: {error_msg}")
        
#         if "403" in error_msg:
#             print("\n   🔧 TO FIX:")
#             print("   1. Go to Firebase Console → Cloud Messaging")
#             print("   2. Enable 'Cloud Messaging API (V1)'")
#             print("   3. Regenerate serviceAccountKey.json with proper permissions")
        
#         elif "404" in error_msg:
#             print("\n   🔧 TO FIX:")
#             print("   1. Verify Firebase project ID matches your app")
#             print("   2. Check if FCM is enabled in Firebase Console")
        
#         return False

# # ==============================
# # 5️⃣ CHECK TODOS COLLECTION
# # ==============================
# def check_todos_collection():
#     """Verify todos collection exists"""
#     print("\n📝 Step 4: Checking todos collection...")
#     try:
#         todos_ref = db.collection("users").document(USER_ID).collection("todos")
#         docs = list(todos_ref.stream())
        
#         if docs:
#             print(f"   ✅ Found {len(docs)} todo(s)")
#             for doc in docs[:3]:  # Show first 3
#                 data = doc.to_dict()
#                 print(f"   📋 {doc.id}: {data.get('task', 'No task name')}")
#         else:
#             print(f"   ⚠️ No todos found")
#             print(f"   → Create a todo to test monitoring")
        
#         return len(docs) > 0
        
#     except Exception as e:
#         print(f"   ❌ Error accessing todos: {e}")
#         return False

# # ==============================
# # 6️⃣ RUN DIAGNOSTICS
# # ==============================
# print(f"\n👤 User ID: {USER_ID}\n")

# # Run all checks
# user_data = verify_user_document()
# fcm_token = get_user_fcm_token(user_data)
# test_result = test_send_notification(fcm_token)
# has_todos = check_todos_collection()

# # ==============================
# # 7️⃣ SUMMARY
# # ==============================
# print("\n" + "=" * 60)
# print("📊 DIAGNOSTIC SUMMARY")
# print("=" * 60)

# checks = [
#     ("User document exists", user_data is not None),
#     ("FCM token found", fcm_token is not None),
#     ("Test notification sent", test_result),
#     ("Todos collection accessible", has_todos)
# ]

# all_passed = all(check[1] for check in checks)

# for name, passed in checks:
#     status = "✅" if passed else "❌"
#     print(f"{status} {name}")

# if all_passed:
#     print("\n🎉 All checks passed! Starting monitoring...\n")
#     print("=" * 60)
    
#     # Start actual monitoring
#     from fcm_monitor import known_todos
#     known_todos = {}
    
#     print("👀 Monitoring for changes (Ctrl+C to stop)...")
    
#     while True:
#         try:
#             todos_ref = db.collection("users").document(USER_ID).collection("todos")
#             docs = todos_ref.stream()
#             current_todos = {}

#             for doc in docs:
#                 doc_data = doc.to_dict()
#                 current_todos[doc.id] = doc_data

#                 # CREATE
#                 if doc.id not in known_todos:
#                     task_name = doc_data.get("task", "New Task")
#                     print(f"🟢 CREATE: {task_name}")
#                     test_send_notification(fcm_token)

#                 # UPDATE
#                 elif known_todos[doc.id] != doc_data:
#                     task_name = doc_data.get("task", "Task Updated")
#                     print(f"🟡 UPDATE: {task_name}")
#                     test_send_notification(fcm_token)

#             # DELETE
#             deleted = set(known_todos.keys()) - set(current_todos.keys())
#             for deleted_id in deleted:
#                 deleted_task = known_todos[deleted_id].get("task", "Unknown Task")
#                 print(f"🔴 DELETE: {deleted_task}")
#                 test_send_notification(fcm_token)

#             known_todos = current_todos
            
#         except KeyboardInterrupt:
#             print("\n\n👋 Monitoring stopped by user")
#             break
#         except Exception as e:
#             print(f"❌ Error: {e}")
        
#         time.sleep(5)
        
# else:
#     print("\n⚠️ Fix the issues above before monitoring can work")
#     print("\n💡 COMMON FIXES:")
#     print("1. Enable Cloud Messaging API in Firebase Console")
#     print("2. Implement FCM token generation in your mobile app")
#     print("3. Save FCM token to: users/{}/fcmToken".format(USER_ID))
#     print("4. Ensure serviceAccountKey.json has correct permissions")



import firebase_admin
from firebase_admin import credentials, firestore, messaging
import time

# ==============================
# 1️⃣ FIREBASE INITIALIZATION
# ==============================
try:
    cred = credentials.Certificate("serviceAccountKey.json")
    firebase_admin.initialize_app(cred)
    print("✅ Firebase Admin SDK initialized successfully")
except Exception as e:
    print(f"❌ CRITICAL: Failed to initialize Firebase: {e}")
    exit(1)

db = firestore.client()

# User ID to monitor
USER_ID = "2kiEBjkKxvcSmkFhrP7jyRarhXS2"

print("=" * 60)
print("🔍 DIAGNOSTIC MODE - Checking FCM Setup")
print("=" * 60)

# ==============================
# 2️⃣ VERIFY USER DOCUMENT EXISTS
# ==============================
def verify_user_document():
    """Check if user document exists in Firestore"""
    print("\n📋 Step 1: Checking user document...")
    try:
        user_doc = db.collection("users").document(USER_ID).get()
        if user_doc.exists:
            print(f"   ✅ User document exists")
            user_data = user_doc.to_dict()
            print(f"   📄 Available fields: {list(user_data.keys())}")
            return user_data
        else:
            print(f"   ❌ User document NOT FOUND")
            return None
    except Exception as e:
        print(f"   ❌ Error accessing Firestore: {e}")
        return None

# ==============================
# 3️⃣ GET FCM TOKEN
# ==============================
def get_user_fcm_token(user_data):
    """Extract FCM token from user data"""
    print("\n🔑 Step 2: Checking FCM token...")
    
    if not user_data:
        print("   ❌ No user data available")
        return None
    
    possible_fields = ["fcmToken", "fcm_token", "FCMToken", "deviceToken", "token"]
    
    for field in possible_fields:
        if field in user_data:
            token = user_data[field]
            print(f"   ✅ Found token in field: '{field}'")
            print(f"   🔑 Token: {token[:50]}..." if len(token) > 50 else f"   🔑 Token: {token}")
            return token
    
    print(f"   ❌ No FCM token found")
    return None

# ==============================
# 4️⃣ TEST NOTIFICATION SENDING
# ==============================
def send_notification(title, body, fcm_token):
    """Send FCM notification"""
    if not fcm_token:
        print("   ⚠️ Cannot send notification: No FCM token")
        return False
    
    try:
        message = messaging.Message(
            notification=messaging.Notification(
                title=title,
                body=body
            ),
            android=messaging.AndroidConfig(
                priority='high',
                notification=messaging.AndroidNotification(
                    sound='default',
                    channel_id='todo_channel'
                )
            ),
            token=fcm_token
        )
        
        response = messaging.send(message)
        print(f"   🔔 Notification sent: {title}")
        return True
        
    except Exception as e:
        print(f"   ❌ ERROR sending notification: {e}")
        return False

def test_send_notification(fcm_token):
    """Test sending a notification"""
    print("\n📨 Step 3: Testing notification send...")
    
    if not fcm_token:
        print("   ⚠️ Skipping: No FCM token available")
        return False
    
    return send_notification(
        "🧪 Test Notification",
        "If you see this, FCM is working!",
        fcm_token
    )

# ==============================
# 5️⃣ CHECK TODOS COLLECTION
# ==============================
def check_todos_collection():
    """Verify todos collection exists"""
    print("\n📝 Step 4: Checking todos collection...")
    try:
        todos_ref = db.collection("users").document(USER_ID).collection("todos")
        docs = list(todos_ref.stream())
        
        if docs:
            print(f"   ✅ Found {len(docs)} todo(s)")
            for doc in docs[:3]:
                data = doc.to_dict()
                print(f"   📋 {doc.id}: {data.get('task', 'No task name')}")
        else:
            print(f"   ⚠️ No todos found")
        
        return len(docs) > 0
        
    except Exception as e:
        print(f"   ❌ Error accessing todos: {e}")
        return False

# ==============================
# 6️⃣ RUN DIAGNOSTICS
# ==============================
print(f"\n👤 User ID: {USER_ID}\n")

user_data = verify_user_document()
fcm_token = get_user_fcm_token(user_data)
test_result = test_send_notification(fcm_token)
has_todos = check_todos_collection()

# ==============================
# 7️⃣ SUMMARY
# ==============================
print("\n" + "=" * 60)
print("📊 DIAGNOSTIC SUMMARY")
print("=" * 60)

checks = [
    ("User document exists", user_data is not None),
    ("FCM token found", fcm_token is not None),
    ("Test notification sent", test_result),
    ("Todos collection accessible", has_todos)
]

all_passed = all(check[1] for check in checks)

for name, passed in checks:
    status = "✅" if passed else "❌"
    print(f"{status} {name}")

if all_passed:
    print("\n🎉 All checks passed! Starting monitoring...\n")
    print("=" * 60)
    
    # Start monitoring
    known_todos = {}
    
    print("👀 Monitoring for changes (Ctrl+C to stop)...")
    print("   - Create a todo to test CREATE notification")
    print("   - Complete a todo to test UPDATE notification")
    print("   - Delete a todo to test DELETE notification\n")
    
    while True:
        try:
            todos_ref = db.collection("users").document(USER_ID).collection("todos")
            docs = todos_ref.stream()
            current_todos = {}

            for doc in docs:
                doc_data = doc.to_dict()
                current_todos[doc.id] = doc_data

                # 🟢 CREATE
                if doc.id not in known_todos:
                    task_name = doc_data.get("task", "New Task")
                    print(f"🟢 CREATE: {task_name}")
                    send_notification(
                        "📝 New Todo Created",
                        f"Task: {task_name}",
                        fcm_token
                    )

                # 🟡 UPDATE
                elif known_todos[doc.id] != doc_data:
                    task_name = doc_data.get("task", "Task Updated")
                    
                    old_completed = known_todos[doc.id].get("completed", False)
                    new_completed = doc_data.get("completed", False)
                    
                    if old_completed != new_completed:
                        status = "✅ Completed" if new_completed else "⏳ Reopened"
                        print(f"🟡 UPDATE: {task_name} - {status}")
                        send_notification(
                            "📋 Todo Status Changed",
                            f"{task_name} - {status}",
                            fcm_token
                        )
                    else:
                        print(f"🟡 UPDATE: {task_name}")
                        send_notification(
                            "✏️ Todo Updated",
                            f"Task: {task_name}",
                            fcm_token
                        )

            # 🔴 DELETE
            deleted = set(known_todos.keys()) - set(current_todos.keys())
            for deleted_id in deleted:
                deleted_task = known_todos[deleted_id].get("task", "Unknown Task")
                print(f"🔴 DELETE: {deleted_task}")
                send_notification(
                    "🗑️ Todo Deleted",
                    f"Removed: {deleted_task}",
                    fcm_token
                )

            known_todos = current_todos
            
        except KeyboardInterrupt:
            print("\n\n👋 Monitoring stopped by user")
            break
        except Exception as e:
            print(f"❌ Error: {e}")
        
        time.sleep(5)
        
else:
    print("\n⚠️ Fix the issues above before monitoring can work")