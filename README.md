# 🛣️ RASTA AI – Road Accountability AI

### AI-Powered Road Damage Detection, Geospatial Evidence Collection, Contractor Accountability and Complaint Monitoring Platform

RASTA AI is a smart road monitoring and accountability platform designed to improve how road damage is identified, documented, reported, and monitored.

The platform combines **Artificial Intelligence, Computer Vision, GPS, Geospatial Mapping, Digital Reporting, and Data Analytics** to create an evidence-based road accountability system.

Instead of depending entirely on manual road inspections and unstructured public complaints, RASTA AI aims to provide a structured digital workflow in which road damage can be detected from images, associated with geographical coordinates, reviewed by a human, and converted into a traceable road report.

---

# 1. The Problem We Are Solving

Road infrastructure is essential for transportation, public safety, economic activity, and everyday life.

However, many communities experience problems such as potholes, damaged road surfaces, delayed maintenance, and a lack of transparent complaint tracking.

## 1.1 Major Problems

### Problem 1: Manual Road Inspection

- Road inspections often depend on manual observation.
- Inspectors must physically travel along roads to identify damaged sections.
- Large road networks take time to inspect.
- Some road damages may remain unnoticed.

### Problem 2: Lack of Structured Evidence

- Citizens may report potholes through phone calls, messages, or photographs.
- Reports may not contain accurate geographical coordinates.
- It can be difficult to identify the exact road section.
- There may be no consistent format for recording road damage.

### Problem 3: Delayed Complaint Resolution

- Citizens may not know whether their complaint has been received.
- Tracking the progress of a road repair can be difficult.
- Previous complaints and their resolution history may not be easily accessible.

### Problem 4: Contractor and Road Work Transparency

- Citizens may not have easy access to relevant road-work information.
- Connecting a damaged road to a contractor, tender, or work order requires reliable records.
- Without verified records, responsibility should not be assigned based on assumptions.

### Problem 5: Lack of Centralized Road Analytics

- Road damage information may be scattered across different records.
- Authorities may find it difficult to identify frequently damaged roads.
- Historical reports can be difficult to compare.
- Maintenance planning may lack a consolidated evidence base.

## 1.2 Core Problem Statement

There is a need for an integrated, evidence-based road monitoring system that can identify road damage, capture its geographical location, organize reports, connect verified infrastructure records, and track complaints through a transparent digital workflow.

---

# 2. Our Proposed Solution

RASTA AI proposes a centralized platform that connects road users, AI-assisted damage detection, geographical mapping, road-work records, and complaint monitoring.

The platform has six major components:

1. **AI-Based Pothole Detection** – Analyze road images using a computer vision model.
2. **GPS-Based Location Capture** – Obtain the device's geographical coordinates separately from image detection.
3. **Geospatial Road Mapping** – Display road locations and reported damage on an interactive map.
4. **Contractor and Tender Record Matching** – Compare road information with available verified contractor and tender records.
5. **Complaint Management** – Create, review, and track road-related complaints.
6. **Analytics Dashboard** – Summarize road damage and complaint information to support maintenance planning.

The main objective is to transform an individual road observation into a structured, reviewable, and traceable digital record.

---

# 3. How RASTA AI Works – Complete Workflow

The following describes the intended end-to-end system.

## Step 1: Road Image Collection

A citizen, field inspector, or authorized user captures a photograph of a damaged road using a mobile phone.

The image is uploaded or selected through the RASTA AI application.

Input:
- Road photograph
- Image file
- Optional road name or description

## Step 2: AI-Based Pothole Detection

The image is processed by a trained YOLO (You Only Look Once) object detection model.

The model identifies possible potholes and returns:

- Detected object class
- Confidence score
- Bounding box coordinates
- Total number of detected potholes
- Image dimensions

Example output:

```json
{
  "success": true,
  "model": "RASTA-Pothole-YOLO",
  "image_width": 1280,
  "image_height": 720,
  "pothole_count": 2,
  "detections": [
    {
      "class": "pothole",
      "confidence": 0.91,
      "bounding_box": [120, 150, 340, 290]
    }
  ]
}
```

This is an illustrative API response, not a measured result from the current application.

**Important:** The confidence score represents the model's confidence in its detection. It does not independently establish the physical severity or depth of a pothole.

## Step 3: GPS Location Capture

The application obtains geographical coordinates using the device's location service.

Example:

- Latitude: 12.96424
- Longitude: 80.04976

The GPS coordinates are collected separately from the AI image detection.

This distinction is important:

- YOLO identifies possible potholes in an image.
- GPS identifies the device's geographical position.
- The application associates the detection with the captured location after checking the evidence.

The system should also record the capture time and location accuracy where available.

## Step 4: Evidence Review and Road Report Creation

The application displays the image, AI detection results, and captured location.

The user or authorized reviewer can verify:

- Whether the detected pothole is genuine.
- Whether the GPS location is appropriate.
- Whether the image is clear.
- Whether additional information is required.

After human review, a structured road report can be created.

A road report may contain:

- Unique report ID
- Image reference
- Detection ID
- Latitude and longitude
- Road name
- Detection details
- Submission date
- Review status

## Step 5: Interactive Road Map

The report location can be displayed on a geographical map.

The map helps users and authorities understand where reported road damage is located.

Potential map capabilities:

- Road damage markers
- Road-wise report visualization
- Location-based filtering
- GPS navigation to reported locations
- Road damage history
- Geographical clustering of reports

The current prototype contains demonstration markers around Poonthandalam village, Kundrathur block.

## Step 6: Contractor and Tender Record Matching

Once the road location and report have been reviewed, the system can compare the road information with available official infrastructure records.

Potential matching information:

- Road name or road segment ID
- Tender ID
- Work order number
- Contractor name
- Project completion date
- Maintenance period

Matching should use reliable official records and appropriate road identifiers.

Possible outcomes:

- Verified Match
- Possible Match – Requires Review
- Contractor Not Verified

**Important:** RASTA AI must not invent contractor names or tender details. If no reliable official record is available, the system must display "Contractor Not Verified".

## Step 7: Complaint Creation and Tracking

After reviewing the road report, an authorized user can create a complaint.

The complaint can contain:

- Complaint ID
- Road report reference
- Description of the problem
- Photograph reference
- Geographical location
- Submission date
- Current complaint status

Possible complaint statuses:

1. Submitted
2. Under Review
3. In Progress
4. Resolved
5. Rejected

A future backend integration can allow authorized administrators to update complaint status and maintain a history of changes.

## Step 8: Analytics and Decision Support

The analytics dashboard can summarize the collected information.

Possible indicators:

- Total road reports
- Number of detected potholes
- High-priority reports
- Road-wise damage distribution
- Complaints submitted
- Complaints in progress
- Resolved complaints
- Contractor record verification status

These insights can help authorities identify roads requiring inspection and plan maintenance activities.

---

# 4. System Architecture

RASTA AI follows a modular architecture.

```text
                 ROAD USER / FIELD INSPECTOR
                            |
                            v
                   FLUTTER MOBILE APP
                            |
             +--------------+--------------+
             |              |              |
             v              v              v
        Image Upload     GPS Capture    User Details
             |              |              |
             +--------------+--------------+
                            |
                            v
                    FASTAPI BACKEND
                            |
             +--------------+--------------+
             |              |              |
             v              v              v
        YOLO AI Model   Location Data   Report Service
             |              |              |
             v              v              v
       Pothole Results  Coordinates    Road Reports
             |              |              |
             +--------------+--------------+
                            |
                            v
                    DATABASE LAYER
                     PostgreSQL
                       + PostGIS
                            |
             +--------------+--------------+
             |              |              |
             v              v              v
       Road Records    Contractor Data   Complaints
             |              |              |
             +--------------+--------------+
                            |
                            v
                   FLUTTER DASHBOARD
                            |
             +--------------+--------------+
             |              |              |
             v              v              v
          Road Map     Complaint View   Analytics
```

This is the proposed integrated architecture. Not every connection shown is implemented in the current prototype.

---

# 5. Technology Stack

| Layer | Technology | Purpose |
|---|---|---|
| Frontend | Flutter | Cross-platform application |
| Programming Language | Dart | Application development |
| AI / Computer Vision | Python | Model development and inference |
| Object Detection | YOLO | Pothole detection |
| Backend | FastAPI | REST API and business logic |
| Database | PostgreSQL | Structured data storage |
| Geospatial Database | PostGIS | Geographic queries and spatial records |
| Mapping | flutter_map | Interactive maps in Flutter |
| Map Data | OpenStreetMap | Road and geographical map data |
| GPS | Geolocator | Device location capture |
| Image Selection | image_picker | Road image selection |
| Local Storage | SharedPreferences | Local application data |
| Mobile AI Runtime | ONNX Runtime | Potential optimized on-device inference |

Some technologies are part of the proposed integration architecture and are not yet connected to the current Flutter prototype.

---

# 6. How Each Technology Works

## 6.1 Flutter and Dart – Frontend

Flutter provides the user interface.

It is responsible for:

- Dashboard
- Image selection
- Detection result display
- GPS location display
- Interactive road map
- Contractor information
- Complaint management
- Analytics dashboard

Flutter allows the application to target Android, iOS, Web, Windows, macOS, and Linux, subject to platform-specific support.

## 6.2 YOLO – Artificial Intelligence

YOLO is an object detection architecture.

It processes an image and predicts objects and their locations within the image.

For RASTA AI:

1. Collect road images.
2. Annotate potholes using bounding boxes.
3. Prepare training and validation datasets.
4. Train a YOLO model.
5. Evaluate the model on unseen images.
6. Export the trained model for deployment.
7. Integrate inference into the application or backend.

The final model's performance must be measured using an appropriate test dataset.

## 6.3 Python and FastAPI – Backend

Python handles AI inference and backend processing.

FastAPI provides endpoints through which Flutter can communicate with the backend.

Proposed endpoints:

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/health` | Check backend availability |
| POST | `/detect` | Analyze road image |
| POST | `/reports` | Create road report |
| GET | `/reports` | Retrieve road reports |
| POST | `/contractors/match` | Match road and contractor records |
| POST | `/complaints` | Create complaint |
| GET | `/complaints` | Retrieve complaints |

## 6.4 PostgreSQL and PostGIS – Database

PostgreSQL stores structured project information.

PostGIS adds geographical data capabilities.

Potential database tables:

- users
- road_segments
- detections
- detection_images
- road_reports
- complaints
- contractors
- tenders
- work_orders
- complaint_status_history

PostGIS can support geographical queries such as finding road reports within a selected area.

## 6.5 OpenStreetMap and flutter_map

OpenStreetMap provides map data.

The Flutter map component displays:

- Roads
- Locations
- Report markers
- Geographic areas

The map is useful for understanding the geographical distribution of road damage.

Production deployment should follow the selected map tile provider's usage policy.

## 6.6 Geolocator – GPS

The Geolocator package obtains device location.

It can provide:

- Latitude
- Longitude
- Accuracy
- Timestamp
- Location updates

GPS location and AI detection are separate operations. The application combines them to create location-associated evidence.

## 6.7 ONNX Runtime – Future Offline AI

A trained model may be exported to ONNX format and optimized for supported mobile devices.

ONNX Runtime can provide an option for running AI inference locally without sending every image to a remote server.

This requires model conversion, compatibility testing, performance optimization, and Android integration.

Offline inference is a planned capability, not a claim that the current prototype already performs offline YOLO detection.

---

# 7. End-to-End Technical Data Flow

The following describes the intended request and response sequence.

### A. Image Detection

Flutter selects an image.

The image is sent to:

`POST /detect`

FastAPI receives the image and passes it to the YOLO model.

YOLO returns detection results.

FastAPI sends the results back to Flutter as JSON.

### B. Location Capture

Flutter uses Geolocator to request permission and obtain GPS coordinates.

The location information is associated with the reviewed detection.

### C. Report Creation

Flutter submits the reviewed detection and location information to:

`POST /reports`

The backend validates the input and stores the road report.

### D. Contractor Matching

The backend searches available road-work, tender, and contractor records.

The result includes a match status and supporting evidence.

### E. Complaint Management

An authorized user creates a complaint.

The backend saves the complaint and its report reference.

Status updates are recorded in complaint history.

### F. Dashboard and Analytics

The frontend requests reports, complaints, and road information.

The backend retrieves the necessary data from PostgreSQL/PostGIS.

The Flutter dashboard presents the results as cards, charts, lists, and map markers.

---

# 8. Proposed User Roles

## Citizen / Road User

- Capture road photographs.
- Select images for analysis.
- View detection results.
- Review GPS information.
- Submit road reports or complaints when authorized.
- Track complaint status.

## Field Inspector

- Inspect reported locations.
- Verify images and geographical coordinates.
- Review AI detection results.
- Update inspection information.

## Administrator / Authority

- View road reports.
- Review complaints.
- Check verified contractor and tender information.
- Update complaint status.
- Monitor road maintenance data.
- Analyze road damage trends.

---

# 9. Project Modules

| Module | Responsibility |
|---|---|
| Dashboard | Overall project overview |
| Detection | Road image selection and detection interface |
| Road Map | Geographic visualization |
| Contractor | Contractor and tender record information |
| Complaints | Complaint creation and tracking interface |
| Analytics | Road damage and complaint summaries |

### Current Prototype Status

The current Flutter prototype includes these six screens.

Some screens use sample demonstration records. Actual YOLO model inference, live backend communication, official contractor records, and authority-connected complaint tracking remain future integration tasks.

---

# 10. Data Reliability and Accountability

RASTA AI is designed around evidence-based reporting.

The following rules are important:

1. AI detection should be treated as an indication, not final proof.
2. GPS coordinates should be stored separately from image detection results.
3. Image and location evidence should be reviewed before creating an official report.
4. AI confidence should not be presented as pothole depth or physical severity.
5. Contractor information should be displayed only when supported by reliable records.
6. Missing official information should be clearly labelled as unverified.
7. Sample statistics must be labelled as demonstration data.
8. Complaint resolution should only be marked complete when supported by an authorized update.

---

# 11. Project Folder Structure

The current Flutter frontend is organized as follows:

```text
RASTA_AI/
|
+-- frontend/
|   |
|   +-- lib/
|   |   |
|   |   +-- main.dart
|   |   |
|   |   +-- models/
|   |   |   +-- rasta_data_models.dart
|   |   |
|   |   +-- screens/
|   |   |   +-- analytics_page.dart
|   |   |   +-- complaint_page.dart
|   |   |   +-- contractor_page.dart
|   |   |   +-- detection_page.dart
|   |   |   +-- map_page.dart
|   |   |
|   |   +-- services/
|   |       +-- rasta_location_service.dart
|   |       +-- rasta_storage_service.dart
|   |
|   +-- android/
|   +-- ios/
|   +-- web/
|   +-- windows/
|   +-- linux/
|   +-- macos/
|   |
|   +-- pubspec.yaml
|   +-- README.md
|
+-- ai_model/       (planned)
|
+-- backend/        (planned)
|
+-- docs/           (planned)
```

The AI model and backend folders represent the proposed expansion of the project and may be developed separately from the current Flutter frontend.

---

# 12. Installation and Running the Project

## Prerequisites

Install:

- Flutter SDK
- Dart SDK (included with Flutter)
- Android Studio or another supported development environment
- Google Chrome for Flutter Web testing
- Git

## Step 1: Clone the repository

```bash
git clone https://github.com/dravidr07/RASTA-AI.git
```

## Step 2: Enter the Flutter project

```bash
cd RASTA-AI/frontend
```

## Step 3: Install dependencies

```bash
flutter pub get
```

## Step 4: Check the project

```bash
flutter analyze
```

## Step 5: Run in Chrome

```bash
flutter run -d chrome
```

## Step 6: Run on an Android device

Connect an Android phone with USB debugging enabled.

Check available devices:

```bash
flutter devices
```

Run:

```bash
flutter run
```

---

# 13. Future Enhancements

The following features can extend RASTA AI into a fully integrated road accountability platform.

### AI Improvements

- Train and validate a dedicated pothole detection dataset.
- Improve detection in different lighting and weather conditions.
- Evaluate precision, recall, and mAP.
- Explore pothole size estimation using calibrated image geometry or additional sensors.
- Optimize the model for Android deployment.

### Geospatial Improvements

- Road-segment identification.
- Location-based report clustering.
- Historical road damage visualization.
- Geographic prioritization for field inspections.

### Backend Improvements

- FastAPI integration.
- PostgreSQL/PostGIS database.
- User authentication and role-based access.
- Secure image storage.
- Report synchronization.

### Accountability Improvements

- Official tender and contractor data integration.
- Work order verification.
- Complaint status history.
- Inspection and repair evidence.
- Administrative reporting.

### Mobile Improvements

- Offline report collection.
- Local AI inference.
- Background synchronization.
- Low-network support.
- Multilingual user interface.

---

# 14. Expected Impact

RASTA AI aims to support:

- Faster identification of potential road damage.
- Structured geographical evidence collection.
- Better organization of road reports.
- Easier access to complaint history.
- More transparent contractor record verification.
- Data-supported road maintenance planning.
- Improved communication between citizens and authorities.

These are intended benefits. Their actual impact will depend on model performance, data quality, system adoption, and integration with official records.

---

# 15. Project Development Roadmap

| Phase | Work | Status |
|---|---|---|
| Phase 1 | Flutter frontend and dashboard | Prototype |
| Phase 2 | Image selection and detection interface | Prototype |
| Phase 3 | GPS and interactive map | Prototype |
| Phase 4 | Contractor and complaint screens | Demo |
| Phase 5 | Analytics dashboard | Demo |
| Phase 6 | Train and integrate YOLO model | Planned |
| Phase 7 | Develop FastAPI backend | Planned |
| Phase 8 | Integrate PostgreSQL/PostGIS | Planned |
| Phase 9 | Connect verified contractor and tender records | Planned |
| Phase 10 | Android offline AI and synchronization | Planned |

---

# 16. Why RASTA AI?

Traditional road monitoring often depends on separate processes for inspection, reporting, geographical identification, and complaint follow-up.

RASTA AI brings these processes into one proposed digital workflow.

Its key idea is simple:

**Detect the road problem → Capture its location → Review the evidence → Create a report → Verify relevant work records → Track the complaint → Analyze the results.**

The objective is not merely to detect potholes, but to help build a more transparent, traceable, and evidence-based road maintenance process.

---

# 17. Project Information

**Project Name:** RASTA AI  
**Full Form:** Road Accountability AI  
**Project Category:** Artificial Intelligence / Computer Vision / Smart Infrastructure / Civic Technology  
**Frontend:** Flutter and Dart  
**AI Framework:** YOLO (planned integration)  
**Backend:** Python and FastAPI (planned)  
**Database:** PostgreSQL and PostGIS (planned)  
**Mapping:** OpenStreetMap and flutter_map  

**Repository:** https://github.com/dravidr07/RASTA-AI

---

### Disclaimer

RASTA AI is an evolving prototype. Demonstration data, sample contractor records, and illustrative API responses are not official government records or validated real-world measurements. AI-generated detections require human review before being treated as confirmed road reports.

**Building accountable roads through evidence, intelligence, and transparency.**
