# Azure deployment

```mermaid
flowchart TB
    Web["Browser"] -->|"Static assets"| SWA["Azure Static Web Apps"]
    Web -->|"HTTPS API"| App["photos-api app"]
    Windows["Windows MAUI"] -->|"HTTPS API"| App
    subgraph ACA["Container Apps environment"]
        App
        Discover["Scheduled discovery job"]
        Index["Event-driven indexing job"]
        Reconcile["Scheduled reconciliation job"]
    end
    ACR["Azure Container Registry"] -->|"photos-api image"| App
    ACR -->|"photos-worker image"| Discover
    ACR -->|"photos-worker image"| Index
    ACR -->|"photos-worker image"| Reconcile
    ACA --> Data["PostgreSQL, Service Bus and storage"]
    ACA --> Vault["Azure Key Vault"]
    ACA --> Monitor["Azure Monitor"]
```

Runtime identities pull images and reach only authorised dependencies. Dev and prod use distinct namespaces, databases, identities and source scopes. The API allows configured browser origins and uses bearer tokens. Deploy topology, region and private networking await the deployment approval.
