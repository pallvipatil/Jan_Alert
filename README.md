# JanAlert – Evidence-Aware Multilingual Local Incident Intelligence and Verification System

**JanAlert** is an Android-based disaster reporting and incident intelligence application designed to improve local emergency reporting, information verification, and disaster response.

The application enables citizens to report incidents such as floods, landslides, road blockages, and other emergencies through text, voice, and multimedia evidence. It combines location-based reporting, multilingual voice assistance, cloud synchronization, and an administrative monitoring system to support faster and more informed disaster response.

## Project Objectives

- Enable citizens to report local emergencies quickly.
- Provide multilingual reporting assistance.
- Capture incident locations and supporting evidence.
- Maintain organized and accessible incident records.
- Support verification and prioritization of incoming reports.
- Improve communication between citizens and emergency response teams.

## Key Features

### 1. Citizen Incident Reporting
- Report floods, landslides, road blockages, and other emergencies.
- Submit incident descriptions and supporting information.
- Capture incident location.

### 2. Multilingual Voice Assistance
- English, Marathi, and Hindi language support.
- Speech recognition for incident reporting.
- Voice-based assistance to simplify report submission.
- Automatic form assistance based on recognized speech.

### 3. Location-Based Reporting
- Capture GPS-based incident locations.
- Associate geographical information with submitted reports.
- Help administrators identify affected areas.

### 4. Multimedia Evidence
- Support incident evidence through photographs and videos.
- Maintain evidence with corresponding incident records.

### 5. Cloud Database and Synchronization
- Firebase Authentication for user authentication.
- Cloud Firestore for storing and synchronizing incident reports.
- Local SQLite storage for report handling and synchronization.

### 6. Officer Dashboard
- View incoming incident reports.
- Organize reports based on priority.
- Monitor submitted incident information.
- Support administrative review and verification.

### 7. Incident Verification Support
- Support evidence-based incident assessment.
- Help identify suspicious, duplicate, or inconsistent submissions where implemented.
- Provide administrators with information for review.

## Technology Stack

| Component | Technology |
|---|---|
| Platform | Android |
| Programming Language | Java |
| IDE | Android Studio |
| Authentication | Firebase Authentication |
| Cloud Database | Firebase Cloud Firestore |
| Local Database | SQLite |
| Build System | Gradle |
| Voice Recognition | Android SpeechRecognizer |
| Minimum Android SDK | API 24 |
| Compile SDK | API 35 |

## Application Architecture

```text
                 CITIZEN
                    |
                    v
             JANALERT ANDROID APP
                    |
          +---------+----------+
          |         |          |
          v         v          v
       Text      Voice      Multimedia
      Reports   Assistance    Evidence
          |         |          |
          +---------+----------+
                    |
                    v
             LOCATION CAPTURE
                    |
                    v
             LOCAL SQLITE DB
                    |
                    v
             FIREBASE CLOUD
                    |
             CLOUD FIRESTORE
                    |
                    v
             OFFICER DASHBOARD
                    |
                    v
           REPORT REVIEW & PRIORITY
                    |
                    v
             RESPONSE SUPPORT
```

## Firebase Configuration

JanAlert uses Firebase services for cloud-based application functionality.

- Firebase Authentication – User authentication.
- Cloud Firestore – Incident report storage and synchronization.
- Firebase project region – `asia-south1` (Mumbai).
- Android application package – `com.janalert.app`.

**Important:** Do not upload your `google-services.json` file if it contains project configuration you do not intend to publish. Never upload service-account private keys, API secrets, passwords, or other credentials.

## Expected Impact

JanAlert aims to make local disaster reporting more accessible, organized, and evidence-aware. By combining multilingual voice assistance, geographical information, multimedia evidence, and centralized incident management, the platform can help citizens communicate emergencies and support officers in reviewing reports and identifying priority incidents.

## Future Scope

- Integration with official emergency response systems.
- Advanced AI-based image and video analysis.
- Improved duplicate incident detection.
- Real-time emergency notifications.
- Disaster risk prediction and hotspot identification.
- Offline-first reporting with reliable synchronization.
- Expanded regional language support.

## Project Information

**Project Name:** JanAlert

**Project Title:** Evidence-Aware Multilingual Local Incident Intelligence and Verification System

**Platform:** Android Application

**Application Package:** `com.janalert.app`

**Project Domain:** Disaster Management | Artificial Intelligence | Emergency Response | Mobile Application Development

## Contributors

Developed as a collaborative academic innovation project.

## License

This project is intended for academic, research, and innovation purposes. Add an appropriate open-source license before permitting public reuse or redistribution.
