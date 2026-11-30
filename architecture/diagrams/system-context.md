# System context

```mermaid
flowchart TB
    Owner["Photo library owner"] -->|"Search and source settings"| Product["Clicks"]
    Product -->|"Authenticate user"| Identity["Microsoft Entra ID"]
    Product -->|"Read originals"| Files["Authorised Azure Files share"]
    Product -.->|"Read originals in development"| Local["Allowlisted local folder"]
```

Later releases can add Azure Blob source discovery, user-authorised Google Takeout import, a separately approved Google Picker flow, and a Windows agent for opted-in local or iCloud folders. The product keeps existing Azure Files originals in place.
