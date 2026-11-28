# 18. Shared Folder & NTFS Permissions Auditor

## 📌 Executive Summary
The **Windows Server & Client Shared Folder & NTFS Permission Auditor** (`inventory/audit_folder_permissions.ps1`) is a dual-layer security analysis tool designed to audit both SMB share-level permissions and underlying NTFS filesystem Access Control Lists (ACLs) across Windows Server (2008 R2 through 2025) and client workstations (Windows 7 through 11).

It identifies security risks, including overly permissive `Everyone` access with Modify/FullControl rights, explicit `Deny` rules, and orphaned or unresolved Security Identifiers (SIDs) resulting from deleted domain accounts.

---

## 🏗️ Architecture & Dual-Layer Security Model

```text
[ Network Client Connection ]
           │
           ▼
┌───────────────────────────────────────────────┐
│ Layer 1: SMB Share-Level Permissions          │
│ (Get-SmbShareAccess / Win32_Share)            │
│ Grants initial network transport gate         │
└───────────────────────┬───────────────────────┘
                        │
                        ▼
┌───────────────────────────────────────────────┐
│ Layer 2: NTFS Filesystem ACLs                 │
│ (Get-Acl / Win32_LogicalFileSecuritySetting)  │
│ Grants file/folder read/write on disk         │
└───────────────────────┬───────────────────────┘
                        │
                        ▼
┌───────────────────────────────────────────────┐
│ Heuristic Risk Classifier                     │
│ Flags Everyone/Modify, Deny rules, & Orphaned │
└───────────────────────┬───────────────────────┘
                        │
                        ▼
┌───────────────────────────────────────────────┐
│ CSV Report Generation                         │
│ Sanitized, double-quote escaped, deduplicated │
└───────────────────────────────────────────────┘
```

---

## ⚡ Execution Methods

### 1. Master Menu Launcher
Select option `[5]` from the Master Console:
```powershell
windows_it_toolkit.ps1 -> [5] Shared Folder & NTFS Permissions Auditor
```

### 2. Standalone Batch Launcher
Run with Administrator privileges:
```cmd
inventory\run_folder_permissions.bat
```

### 3. Cloud One-Liner Tool Dispatcher
```powershell
powershell -Command "irm https://toolkit.omvihub.in | iex" -Tool 5
```

---

## 🔍 Audit Scope Modes

1. **Auto-Discover Local SMB Shares (Recommended)**:
   Scans all active file shares (excluding administrative shares `C$`, `ADMIN$`, `IPC$`), extracts share permissions, and maps underlying directory NTFS ACLs.

2. **Audit Custom Directory Path**:
   Prompts administrator to input any local directory (e.g., `D:\Data\Accounts`) to perform a recursive NTFS ACL audit.

3. **Audit Root Drives**:
   Scans the root directory of all local fixed drives (`C:\`, `D:\`, etc.) to verify top-level folder security posture.

---

## 📊 Generated Output & Reports

Reports are automatically generated and preserved in:
- `C:\SysMaster\reports\folder_permissions.csv` (Consolidated master log)
- `C:\SysMaster\reports\folder_permissions_<ComputerName>_<Timestamp>.csv` (Timestamped forensic snapshot)

### CSV Fields Captured
- `ScanTimestamp`: UTC/Local scan time.
- `ComputerName`: Host machine audited.
- `LoggedOnUser`: User account executing the audit.
- `ShareName`: SMB share name (if applicable).
- `FolderPath`: Physical filesystem path.
- `Identity`: Security Principal (Domain\User, Group, or Orphaned SID).
- `AccessControlType`: `Allow` or `Deny`.
- `FileSystemRights`: Granular rights (`FullControl`, `Modify`, `ReadAndExecute`, etc.).
- `IsInherited`: Whether permissions are inherited from parent container.
- `RiskFlag`: Identified risk flag (e.g., `[RISK] Everyone Full Control`, `[WARNING] Orphaned SID`).
