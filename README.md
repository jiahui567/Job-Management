#  Job Management System (Vehicle Service Management App)

A **Flutter + Firebase** mobile application designed to help **vehicle service centers** efficiently manage their daily operations.  
The system provides complete control over **jobs, mechanics, spare parts, customers, and invoices**, giving service managers an organized way to track and automate workshop workflows.

---

##  Overview

The **Job Management System** was developed to simplify the administrative tasks faced by vehicle service managers.  
It provides a **centralized digital platform** for managing customer relationships, vehicle service records, spare parts, and mechanic assignments — all in real time through Firebase integration.

The app aims to improve **productivity, accuracy, and transparency** in workshop operations while maintaining a simple and intuitive interface.

---

##  Core Features

###  Job & Service Management
- Create, update, and track service jobs.
- Assign jobs to specific mechanics.
- Record service progress and completion details.

###  Spare Part Management
- Add and manage spare parts inventory.
- Track stock levels and part usage per job.
- Link spare parts directly to service invoices.

###  Mechanic Management
- Maintain mechanic profiles with skill sets.
- Assign jobs based on availability and specialization.
- Monitor task completion and performance.

###  Vehicle & Customer Relationship Management (CRM)
- Register customers and their vehicles.
- Maintain full service history per vehicle.
- Enable better communication and customer satisfaction.

###  Invoicing System
- Generate digital invoices after job completion.
- Automatically include parts, services, and labor costs.
- Store invoice data securely in Firebase.

###  Cloud Integration
- All data (jobs, customers, vehicles, invoices) is stored in **Firebase Firestore**.
- **Real-time updates** across devices for seamless collaboration.
- Secure **authentication and role-based access control**.

---

## 🧰 Tech Stack

| Component | Technology |
|------------|-------------|
| **Framework** | Flutter (Dart) |
| **Backend** | Firebase (Firestore, Auth) 
| **Database** | Cloud Firestore |
| **Authentication** | Firebase Auth |
| **Platform** | Android |
| **Version Control** | GitHub |

---

## 🚀 Installation & Setup

### Prerequisites
- Flutter SDK installed  
- Android Studio  
- Firebase project configured

### Steps
```bash
#  Clone the repository
git clone https://github.com/jiahui567/Job-Management.git
cd Job-Management

#  Get Flutter dependencies
flutter pub get

#  Run the app
flutter run
