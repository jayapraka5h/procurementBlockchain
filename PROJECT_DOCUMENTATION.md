# Smart Vehicle Procurement System - Project Documentation

## 1. Project Overview

The **Smart Vehicle Procurement System** is a secure, blockchain-enabled platform for buying and selling vehicles. It ensures transparency and trust by recording every vehicle ownership transfer in an immutable ledger using **SHA-256 cryptography**.

### Key Features:

- **Immutable Ledger**: Every transaction (Genesis -> Sale -> Resale) is linked via cryptographic hashes.
- **Role-Based Access**: Specialized dashboards for Buyers, Sellers, and Admins.
- **Secure Transactions**: Ownership history is verifiable and tamper-evident.
- **User Data Protection**: Soft-delete mechanism ensures user records are preserved (marked as `REJECTED` instead of deleted).
- **Interactive UI**: Modern, responsive interface built with Tailwind CSS.

---

## 2. Technology Stack

### Backend

- **Language**: Java 17+
- **Framework**: Spring Boot 3.2.1
- **Build Tool**: Maven
- **Database**:
  - Development: H2 (In-memory)
  - Production Ready: MySQL / PostgreSQL (Drivers included in `pom.xml`)

### Frontend

- **Template Engine**: Thymeleaf (Server-side rendering)
- **Styling**: Tailwind CSS (via CDN) + Custom CSS (`index.html` headers)
- **Fonts**: Google Fonts (Inter, Playfair Display, JetBrains Mono)

---

## 3. Libraries & Dependencies (`pom.xml`)

| Library                          | Purpose                                           |
| :------------------------------- | :------------------------------------------------ |
| `spring-boot-starter-web`        | Core web functionality (Tomcat, REST, MVC).       |
| `spring-boot-starter-data-jpa`   | Database interactions using Hibernate/JPA.        |
| `spring-boot-starter-thymeleaf`  | Frontend templating engine for dynamic HTML.      |
| `spring-boot-starter-validation` | Form validation (Email, Password constraints).    |
| `h2`                             | In-memory database for local development/testing. |
| `mysql-connector-j`              | JDBC driver for MySQL connections.                |
| `postgresql`                     | JDBC driver for PostgreSQL connections.           |

---

## 4. Algorithms & Logic

### A. Blockchain Implementation (SHA-256)

The core "trust" mechanism uses a simplified blockchain structure.

- **Genesis Block**: Created when a Seller adds a new vehicle.
  - `Previous Hash`: `0000...0000` (64 zeros)
  - `Current Hash`: `SHA256(VehicleNumber + SellerID + Price + Timestamp)`
- **Transaction Block**: Created when a vehicle is purchased or resold.
  - `Previous Hash`: The `Current Hash` of the vehicle's last state.
  - `Current Hash`: `SHA256(VehicleNumber + BuyerID + Timestamp + PreviousHash)`

**Benefit**: This creates a chain. If any previous record is altered in the database, the hashes of all subsequent blocks will become invalid, alerting the system to tampering.

**(See: `src/main/java/com/smartvehicle/service/VehicleService.java`)**

### B. Ownership Transfer

1. **Purchase**:
   - Status changes from `AVAILABLE` to `SOLD`.
   - Buyer is assigned to the vehicle.
   - A new block is added to the `TransferHistory` table.
2. **Resale**:
   - The current `Buyer` becomes the new `Seller`.
   - The vehicle status is reset to `AVAILABLE`.
   - Price and Description are updated.
   - The vehicle re-enters the marketplace, ready for a new chain link.

### C. Sequential Identification

- Admin tables use dynamic row counting (1, 2, 3...) instead of raw Database IDs (101, 105, 209). This provides a cleaner UI for administrators.

---

## 5. How to Run the Application

### Prerequisites

- JDK 17 or higher installed.
- Maven installed (or use the included wrapper if available).

### Steps

1. **Clone/Download** the repository.
2. **Open Terminal** in the project root folder.
3. **Run the Start Script**:
   - **Windows**: Double-click `run_debug.ps1` OR run via PowerShell:
     ```powershell
     .\run_debug.ps1
     ```
   - **Linux/Mac**:
     ```bash
     mvn spring-boot:run
     ```
4. **Access the App**:
   - Open Browser: [http://localhost:8080](http://localhost:8080)
   - **Default Admin Credentials**:
     - Login: `admin`
     - Password: `admin` (Created on first run)

### Project Structure (Key Files)

- `src/main/resources/templates/` - HTML Files (Frontend)
- `src/main/java/com/smartvehicle/controller/` - Java Controllers (Backend Logic)
- `src/main/java/com/smartvehicle/service/` - Business Logic & Blockchain Algorithms
- `index.html` - Root homepage (Copy of template for GitHub visibility)

---

## 6. Workflow Guide

### Buyer Flow

1. **Register/Login** as a Buyer.
2. **Dashboard**: View available vehicles.
3. **Purchase**: Click "Buy Now" to transfer ownership.
4. **History**: View the blockchain ledger of any vehicle.
5. **Resell**: List a purchased vehicle back on the market.

### Seller Flow

1. **Register/Login** as a Seller.
2. **Add Vehicle**: Upload details, price, and images.
3. **Manage**: View your listed vehicles and their status (Available/Sold).

### Admin Flow

1. **Login** as Admin.
2. **Dashboard**: View system stats (Sales, Users, Inventory).
3. **Manage Users**: Approve/Reject sellers, manage buyers (Soft Delete protection enabled).
4. **Transactions**: View global transfer history.
