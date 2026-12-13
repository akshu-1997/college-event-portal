# College Event and Workshop Management System

A full-stack, production-ready **College Event and Workshop Management System** built with **Java 17**, **Spring Boot 3.2.5**, **Spring MVC**, **Spring Data JPA**, **Spring Security 6**, **Thymeleaf**, **MySQL 8+**, and **OpenPDF**.

---

## 1. Project Folder Structure

```text
college-event-portal/
├── pom.xml
├── README.md
└── src/
    ├── main/
    │   ├── java/com/college/events/
    │   │   ├── CollegeEventPortalApplication.java
    │   │   ├── config/          # AsyncConfig, WebMvcConfig, GlobalModelAdvice
    │   │   ├── controller/      # PublicController, StudentAuthController, StudentPortalController, AdminController, CustomErrorController, GlobalExceptionHandler
    │   │   ├── dto/             # StudentRegistrationDto, StudentProfileUpdateDto, EventFormDto, ScheduleFormDto
    │   │   ├── model/           # User, Student, Admin, Event, Workshop, Registration, Attendance, Certificate, EventSchedule, Announcement, ContactMessage + enums/
    │   │   ├── repository/      # Spring Data JPA repositories
    │   │   ├── security/        # SecurityConfig, StudentUserDetailsService, AdminUserDetailsService
    │   │   ├── service/         # RegistrationService, StudentService, AttendanceService, ScheduleService, DataInitializer + interfaces/ + impl/
    │   │   └── util/            # CodeGeneratorUtil, FileStorageUtil
    │   └── resources/
    │       ├── application.properties
    │       ├── schema.sql
    │       ├── static/
    │       │   ├── css/styles.css
    │       │   ├── js/app.js
    │       │   └── images/      # college-logo.png, hero-campus.png, category artwork
    │       └── templates/       # Thymeleaf views (index, about, contact, verify-certificate, events/, student/, admin/, error/, fragments/)
    └── test/
        ├── java/com/college/events/CollegeEventPortalIntegrationTests.java
        └── resources/application.properties
```

---

## 2. Java OOP Concepts Implementation (VTU Micro-Project)

### A. Classes & Objects
Core domain entities are modeled as cohesive classes with encapsulation, constructors, validation annotations, and business methods:
- `User`, `Student`, `Admin`, `Event`, `Workshop`, `Registration`, `Attendance`, `Certificate`, `EventSchedule`, `Announcement`, `ContactMessage`.

### B. Inheritance
Implemented using **Java Inheritance** + **JPA `JOINED` table inheritance**:
- `User` (`com.college.events.model.User`) is an `abstract` base class containing shared identity and authentication fields (`id`, `fullName`, `email`, `passwordHash`, `role`, `active`, `createdAt`, `updatedAt`) and abstract methods `getPortalIdentifier()` and `getPortalRoleLabel()`.
  - `Student extends User` adds `usn`, `department`, `semester`, `phoneNumber`, `bio`.
  - `Admin extends User` adds `adminCode`, `designation`, `lastLoginAt`.
- `Event` (`com.college.events.model.Event`) is the base event entity.
  - `Workshop extends Event` adds `instructorName`, `prerequisites`, `skillLevel`, and `kitProvided`.

### C. Interfaces
Defined in `com.college.events.service.interfaces`:
- `CertificateGenerator` → implemented by `PdfCertificateGeneratorService` (OpenPDF generation + ownership-checked retrieval).
- `EventManager` → implemented by `EventServiceImpl` (event lifecycle, search, status transitions).
- `NotificationService` → implemented by `AsyncNotificationService`.

### D. Multithreading
Configured in `com.college.events.config.AsyncConfig` (`@EnableAsync`):
- **`ExecutorService` (`certificateExecutorService`)**: `PdfCertificateGeneratorService.generateBatchCertificatesAsync(Long eventId)` uses a fixed 4-thread pool (`Executors.newFixedThreadPool(4)`) and `CompletableFuture` to generate PDF certificates for eligible `PRESENT` participants concurrently, with `synchronized` + `@Transactional` + DB unique constraints preventing duplicate certificates.
- **`ThreadPoolTaskExecutor` (`eventTaskExecutor`)**: `AsyncNotificationService` executes registration confirmations, certificate notices, and announcement broadcasts on background worker threads via `@Async("eventTaskExecutor")`.

---

## 3. MySQL Database Setup

1. Install **MySQL 8.0+**.
2. Create the schema (or let Hibernate + `createDatabaseIfNotExist=true` initialize it):
   ```bash
   mysql -u root -p < src/main/resources/schema.sql
   ```
3. Configure database credentials via environment variables (or edit `src/main/resources/application.properties` for local dev):
   - `DB_URL` (default: `jdbc:mysql://localhost:3306/college_event_portal?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata`)
   - `DB_USERNAME` (default: `root`)
   - `DB_PASSWORD` (default: `root`)

---

## 4. Secure Administrator Account Initialization

- There is **no public admin registration** and **no admin link** on the public homepage.
- Set these environment variables before starting the application for the first time:
  ```bash
  export ADMIN_ID=ADMIN-VIT-001
  export ADMIN_EMAIL=admin@vitcampus.edu.in
  export ADMIN_NAME="Portal Administrator"
  export ADMIN_PASSWORD="YourStrongAdminPassword!2026"
  ```
- If `ADMIN_PASSWORD` is omitted on first startup, `DataInitializer` generates a one-time random 14-character password, stores only its **BCrypt** hash in MySQL, and prints the bootstrap password once to the server console.
- Access the private Admin Portal at: `http://localhost:8080/admin/login`

---

## 5. Running in IntelliJ IDEA or Eclipse

### IntelliJ IDEA
1. **File → Open** → select the `college-event-portal` folder (containing `pom.xml`).
2. Wait for Maven to download dependencies and ensure Project SDK is **Java 17**.
3. Set Run Configuration environment variables (`DB_USERNAME`, `DB_PASSWORD`, `ADMIN_PASSWORD`).
4. Run `CollegeEventPortalApplication.main()`.
5. Open `http://localhost:8080`.

### Eclipse (Spring Tool Suite / Eclipse IDE for Enterprise Java)
1. **File → Import → Maven → Existing Maven Projects** → select `college-event-portal`.
2. Right-click project → **Maven → Update Project**.
3. Right-click `CollegeEventPortalApplication.java` → **Run As → Java Application** (configure environment variables in Run Configurations).

### Command Line (Maven)
```bash
mvn test
mvn spring-boot:run
```

---

## 6. Online Deployment Guide

1. Provision a managed **MySQL 8** database (e.g., AWS RDS, Railway MySQL, PlanetScale/Aiven).
2. Build the production JAR:
   ```bash
   mvn clean package -DskipTests
   ```
3. Deploy `target/college-event-portal-1.0.0.jar` to any Java 17 host (Railway, Render, AWS Elastic Beanstalk, Azure App Service, or a Linux VPS with systemd/Nginx).
4. Set environment variables on the host:
   - `PORT=8080`
   - `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`
   - `ADMIN_ID`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`
   - `JPA_DDL_AUTO=validate` (after initial schema creation)
