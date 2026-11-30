# Entity relationship view

```mermaid
erDiagram
    USER ||--o{ SOURCE : owns
    USER ||--o{ IMAGE : owns
    SOURCE ||--o{ IMAGE_LOCATION : tracks
    IMAGE ||--o{ IMAGE_LOCATION : has
    IMAGE ||--o| IMAGE_METADATA : has
    IMAGE ||--o{ IMAGE_EMBEDDING : has
    MODEL_VERSION ||--o{ IMAGE_EMBEDDING : identifies
    SOURCE ||--o{ SYNC_CHECKPOINT : checkpoints
    SOURCE ||--o{ INDEXING_JOB : schedules
    INDEXING_JOB ||--o{ INDEX_WORK_ITEM : tracks
    INDEX_WORK_ITEM ||--o{ OUTBOX_MESSAGE : dispatches
```

A pending or tombstoned location may carry source-generation state without a live image reference. All user-owned rows and their references carry tenant and user scope.

## Future interactions

```mermaid
erDiagram
    USER ||--o{ CONVERSATION : owns
    CONVERSATION ||--o{ CONVERSATION_MESSAGE : includes
    USER ||--o{ SEARCH_HISTORY : owns
    CONVERSATION |o--o{ SEARCH_HISTORY : contextualises
```

Conversations and persistent search history need a retention decision before release.
