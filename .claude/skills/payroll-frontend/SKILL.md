---
name: payroll-frontend
description: Skill untuk mengembangkan dan memelihara Aplikasi Penggajian (Payroll System) frontend React. Gunakan saat menambah fitur, memperbaiki bug, atau memodifikasi halaman penggajian, karyawan, laporan, dashboard, dan komponen UI lainnya. Mencakup panduan arsitektur, konvensi kode, dan referensi lengkap project.
---

# Payroll Frontend - React Application Skill

Aplikasi Penggajian (Payroll Management System) - Frontend React untuk manajemen gaji karyawan dengan fitur perhitungan PPh 21, BPJS, slip gaji digital, dan laporan Excel.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | React 18.2 (Create React App) |
| Routing | React Router DOM 6.11.2 |
| UI | React Bootstrap 2.7.4 + Bootstrap 5.3.0 |
| HTTP Client | Axios 1.3.4 |
| Charts | Chart.js 4.5.1 + react-chartjs-2 5.3.1 |
| Excel Export | xlsx 0.18.5 |
| Icons | react-icons 4.9.0 |

## Project Structure

```
src/
├── App.js                          # Root component & routing definitions
├── config.js                       # API base URL config
├── index.js                        # React entry point
├── index.css                       # Global styles
│
├── pages/                          # Page components (per feature)
│   ├── auth/                       # Login, Register, Unauthorized
│   │   ├── AuthLoginPages.js
│   │   ├── AuthRegisterPages.js
│   │   └── UnauthorizedPage.js
│   ├── dashboard/                  # Analytics dashboard
│   │   └── DashboardPages.js
│   ├── karyawan/                   # Employee CRUD
│   │   ├── KaryawanPages.js        # List
│   │   ├── KaryawanCreatePages.js  # Create
│   │   └── KaryawanEditPages.js    # Edit
│   ├── jabatan/                    # Position CRUD
│   ├── golongan/                   # Paygrade CRUD
│   ├── pendapatan/                 # Income/Allowance CRUD
│   ├── potongan/                   # Deduction CRUD
│   ├── penggajian/                 # Payroll processing
│   │   ├── PenggajianPages.js      # Payroll list
│   │   └── PenggajianInputPages.js # Payroll input/calculation
│   ├── laporan/                    # Reports (PPh, BPJS, Salary)
│   │   └── LaporanPages.js
│   ├── profil/                     # Company profile
│   ├── user/                       # User management
│   ├── profile/                    # User profile & password
│   ├── settings/                   # System settings (admin)
│   └── rbac/                       # RBAC test page
│
├── services/                       # API service layer (Axios)
│   ├── HTTPService.js              # Axios instance + interceptors
│   ├── AuthService.js              # Authentication & authorization
│   ├── RBACService.js              # RBAC management
│   ├── KaryawanService.js          # Employee API
│   ├── GajiService.js              # Payroll API
│   ├── GajiDetailService.js        # Payroll detail API
│   ├── JabatanService.js           # Position API
│   ├── GolonganService.js          # Paygrade API
│   ├── PendapatanService.js        # Income API
│   ├── PotonganService.js          # Deduction API
│   ├── ProfilService.js            # Company profile API
│   ├── UserService.js              # User management API
│   ├── LaporanService.js           # Report API
│   └── pendapatandetail.js         # Income detail API
│
├── widgets/                        # Reusable components
│   ├── commons/                    # Shared components
│   │   ├── Layout.js               # Main app layout (sidebar + content)
│   │   ├── Sidebar.js              # Navigation sidebar (role-based)
│   │   ├── ProtectedRoute.js       # Route guard (RBAC)
│   │   ├── AdvancedTable.js        # Data table (sort/filter/paginate)
│   │   ├── ToastProvider.js        # Toast notification system
│   │   ├── NavigationWidget.js     # Page header/breadcrumb
│   │   ├── LoadingOverlay.js       # Loading spinner
│   │   └── PaginatorWidget.js      # Pagination controls
│   ├── karyawan/                   # Employee-specific widgets
│   ├── golongan/                   # Paygrade-specific widgets
│   ├── pendapatan/                 # Income-specific widgets
│   ├── potongan/                   # Deduction-specific widgets
│   └── Penggajian/                 # Payroll-specific widgets
│
├── utils/                          # Utility functions
│   ├── PPh21Calculator.js          # PPh 21 tax calculator (UU HPP)
│   ├── exportToExcel.js            # Excel file generation
│   ├── helpers.js                  # Currency formatting, helpers
│   └── sortingAlgorithms.js        # Data sorting utilities
│
└── hooks/                          # Custom React hooks
    └── useToast.js                 # Toast notification hook
```

## Conventions & Patterns

### Naming Conventions
- **Pages:** `<Feature>Pages.js`, `<Feature>CreatePages.js`, `<Feature>EditPages.js`
- **Services:** `<Feature>Service.js` — exports object with `list()`, `create()`, `get()`, `edit()`, `delete()`
- **Widgets:** `<Feature>Widget.js` or descriptive name
- **Routes:** lowercase plural (`/karyawan`, `/penggajian`, `/laporan`)

### Service Layer Pattern
Setiap service mengikuti pola yang sama:
```javascript
import HTTPService from "./HTTPService";

const ServiceName = {
  list: (query) => HTTPService.get(`/endpoint?${query}`),
  create: (data) => HTTPService.post("/endpoint", data),
  get: (id) => HTTPService.get(`/endpoint/${id}`),
  edit: (id, data) => HTTPService.put(`/endpoint/${id}`, data),
  delete: (id) => HTTPService.delete(`/endpoint/${id}`),
};
export default ServiceName;
```

### Page Component Pattern
```jsx
import React, { useState, useEffect } from "react";
import { Container, Card, Table, Button } from "react-bootstrap";
import Layout from "../../widgets/commons/Layout";
import Service from "../../services/FeatureService";

const FeaturePages = () => {
  const [data, setData] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    try {
      const response = await Service.list("");
      setData(response.data.results || []);
    } catch (error) {
      console.error(error);
    } finally {
      setLoading(false);
    }
  };

  return (
    <Layout>
      <Container fluid>
        {/* Page content */}
      </Container>
    </Layout>
  );
};
export default FeaturePages;
```

### Route Protection Pattern
```jsx
// Di App.js
<Route path="/feature" element={
  <ProtectedRoute requiredRoles={['admin', 'hr_staff', 'manager']}>
    <FeaturePages />
  </ProtectedRoute>
} />
```

## Authentication & RBAC

### Auth Flow
1. Login via `POST /user/login` → JWT token
2. Token disimpan di `localStorage` (key: `TOKEN`)
3. User info disimpan di `localStorage` (key: `USER`)
4. HTTPService interceptor otomatis menambahkan header `x-access-token`
5. Response 401 → auto logout & redirect ke login

### AuthService API
```javascript
AuthService.login(email, password)        // Login
AuthService.logout()                      // Logout & redirect
AuthService.isLoggedIn()                  // Cek status login
AuthService.getToken()                    // Get JWT token
AuthService.getUser()                     // Get user object
AuthService.getRole()                     // Get role string
AuthService.hasRole(role)                 // Cek role tertentu
AuthService.hasAnyRole(roles)             // Cek salah satu role
AuthService.hasRoleOrHigher(role)         // Cek role hierarchy
AuthService.changePassword(old, new)      // Ganti password
```

### Role Hierarchy (tinggi → rendah)
1. **admin** — Full access
2. **manager** — View all, approve payroll
3. **hr_staff** — Manage employees, positions, create payroll
4. **finance** — Manage income/deductions, reports
5. **employee** — View own profile & slip gaji

### Route → Role Mapping
| Route | Roles yang Diizinkan |
|-------|---------------------|
| `/dashboard` | Semua authenticated |
| `/karyawan` | admin, hr_staff, manager |
| `/jabatan`, `/golongan` | admin, hr_staff, manager |
| `/pendapatan`, `/potongan` | admin, hr_staff, manager, finance |
| `/penggajian` | admin, hr_staff, finance |
| `/laporan` | admin, hr_staff, manager, finance |
| `/user` | admin |
| `/settings` | admin |
| `/profile` | Semua authenticated |

## Key Features

### 1. Dashboard Analytics
- Chart.js untuk visualisasi data
- Total karyawan, ringkasan gaji
- Statistik penggajian bulanan
- Tracking kepatuhan (BPJS, PPh, pembayaran tepat waktu)

### 2. PPh 21 Calculator (`utils/PPh21Calculator.js`)
- Tarif progresif sesuai UU HPP Indonesia
- PTKP berdasarkan status pernikahan & tanggungan
- Bracket pajak: 5%, 15%, 25%, 30%, 35%
- Biaya Jabatan 5% (max 6 juta/tahun)

### 3. Excel Export (`utils/exportToExcel.js`)
- Library: xlsx
- Endpoint export: slip-excel, gaji-excel, pph-excel, bpjs-excel
- Response berupa blob → download file

### 4. Toast Notifications
- Provider: `ToastProvider.js` (wrap di root)
- Hook: `useToast()` → `{ showToast }`
- Tipe: success, error, warning, info

### 5. Advanced Table (`widgets/commons/AdvancedTable.js`)
- Sorting per kolom
- Filtering/search
- Pagination
- Customizable columns

## Backend API

- **Base URL:** `http://localhost:4000` (config.js)
- **Proxy:** package.json proxy ke localhost:4000
- **Backend repo:** Terpisah (Node.js + Express + MySQL)
- **Lihat skill:** `api-payroll` untuk detail lengkap API

### Response Formats
```javascript
// List (paginated)
{ page, next, prev, numberOfPage, total, results: [...] }

// Single
{ success: true, data: {...}, message: "..." }

// Error
{ error: "Error message" }
```

## Database Tables (MySQL)

| Tabel | Deskripsi | PK |
|-------|-----------|-----|
| tbluser | User & auth | email |
| tblkaryawan | Karyawan | ID_Karyawan |
| tblgaji | Rekap gaji | ID_Gaji |
| tblpendapatan | Jenis pendapatan | ID_Pendapatan |
| tblpendapatandetail | Detail pendapatan/gaji | ID_PendapatanDetail |
| tblpotongan | Jenis potongan | ID_Potongan |
| tblpotongandetail | Detail potongan/gaji | ID_PotonganDetail |
| tbljabatan | Jabatan | ID_Jabatan |
| tblgolongan | Golongan | ID_Golongan |
| tblprofil | Profil perusahaan | ID_Profil |

### Key Relationships
- `tblkaryawan.ID_Golongan` → `tblgolongan`
- `tblkaryawan.ID_Jabatan` → `tbljabatan`
- `tblgaji.ID_Karyawan` → `tblkaryawan`
- `tblgaji.ID_Profil` → `tblprofil`
- `tblpendapatandetail.ID_Gaji` → `tblgaji`
- `tblpotongandetail.ID_Gaji` → `tblgaji`

## Commands

```bash
# Development
npm start              # Start dev server (port 3000)
npm run build          # Production build
npm test               # Run tests

# Backend harus jalan di port 4000
```

## Checklist Saat Menambah Fitur Baru

1. Buat **Service** di `src/services/` mengikuti pola service layer
2. Buat **Pages** di `src/pages/<feature>/` (List, Create, Edit)
3. Buat **Widgets** jika ada komponen reusable di `src/widgets/<feature>/`
4. Tambahkan **Route** di `App.js` dengan `ProtectedRoute`
5. Tambahkan **menu** di `Sidebar.js` dengan role-based visibility
6. Gunakan **Layout** component sebagai wrapper halaman
7. Gunakan **useToast** untuk notifikasi
8. Gunakan **AdvancedTable** untuk tabel data
9. Format currency dengan helper dari `utils/helpers.js`
