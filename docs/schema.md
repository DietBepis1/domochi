# Database schema

Entity-relationship diagram of the Postgres schema, as of migration `20261225230000`
(`db/schema.rb` is the source of truth). Rails' internal tables (`schema_migrations`,
`ar_internal_metadata`) are omitted.

GitHub renders the diagram below. To open it in Lucidchart, use **diagram as code** →
**Mermaid** and paste the contents of the code block.

```mermaid
erDiagram
    organizations ||--o{ properties : owns
    organizations |o--o{ users : employs
    organizations ||--o{ templates : owns
    users ||--o{ sessions : "signs in with"
    properties ||--o{ tasks : has
    properties ||--o{ leases : "rented under"
    templates ||--o{ leases : generates
    templates ||--o{ lease_amendments : generates
    leases |o--o{ leases : "renewed as"
    leases ||--o{ lease_amendments : "amended by"
    leases ||--o{ lease_term_versions : "has terms"
    lease_amendments |o--o| lease_term_versions : produces

    organizations {
        bigint id PK
        string name
        string address_line_1
        string address_line_2 "nullable"
        string city
        string region
        string country "ISO 3166-1 alpha-2"
        string postal_code
        timestamptz created_at
        timestamptz updated_at
    }

    users {
        bigint id PK
        bigint organization_id FK "nullable; null for tenants"
        string email_address UK
        string password_digest
        string first_name
        string middle_name "nullable"
        string last_name "nullable"
        string phone_number "nullable"
        string role "admin, manager, tenant"
        timestamptz created_at
        timestamptz updated_at
    }

    sessions {
        bigint id PK
        bigint user_id FK
        string ip_address "nullable"
        string user_agent "nullable"
        timestamptz created_at
        timestamptz updated_at
    }

    properties {
        bigint id PK
        bigint organization_id FK
        string address_line_1
        string address_line_2
        string city
        string region
        string country
        string postal_code
        json data
        timestamptz created_at
        timestamptz updated_at
    }

    tasks {
        bigint id PK
        bigint property_id FK
        string kind "maintenance, payment, complaint, inspection, utility_request"
        string details
        timestamptz completed_at "nullable"
        timestamptz created_at
        timestamptz updated_at
    }

    templates {
        bigint id PK
        bigint organization_id FK
        string name
        string kind "lease, amendment"
        timestamptz created_at
        timestamptz updated_at
    }

    leases {
        bigint id PK
        bigint property_id FK
        bigint template_id FK "must be a lease template"
        bigint renewed_from_id FK "nullable; the lease this renews"
        string status "draft, awaiting_signatures, active, expired, terminated, cancelled"
        timestamptz executed_at "nullable"
        timestamptz ended_at "nullable"
        timestamptz created_at
        timestamptz updated_at
    }

    lease_amendments {
        bigint id PK
        bigint lease_id FK
        bigint template_id FK "must be an amendment template"
        string kind "amendment, termination"
        string status "draft, awaiting_signatures, executed, cancelled"
        date effective_on
        text description "nullable"
        timestamptz executed_at "required once executed"
        timestamptz created_at
        timestamptz updated_at
    }

    lease_term_versions {
        bigint id PK
        bigint lease_id FK
        bigint lease_amendment_id FK,UK "nullable; null for original terms"
        integer schema_version
        daterange effective_range "never overlaps per lease"
        date start_date
        date end_date "nullable; month-to-month"
        jsonb terms "validated against lease_terms schema"
        string currency "generated from terms"
        bigint rent_cents "generated from terms"
        integer rent_due_day "generated from terms"
        timestamptz created_at
        timestamptz updated_at
    }
```

## Rules the diagram doesn't show

- **Lease terms are versioned snapshots.** Each `lease_term_versions` row is a complete set
  of terms in effect for its `effective_range` (`[start, end)`, with an unbounded end
  meaning still in effect). An exclusion constraint (`lease_term_versions_no_overlap`)
  guarantees one lease never has two versions in effect on the same day. The current terms
  are the row whose range contains today.
- **`terms` is validated against a versioned JSON Schema** in
  `app/schemas/lease_terms/v<schema_version>.json`. `currency`, `rent_cents` and
  `rent_due_day` are stored generated columns that Postgres derives from `terms`, so they
  can't drift from it.
- **Template kind must match its use.** A lease's template must be a `lease` template, and
  an amendment's must be an `amendment` template, from the same organization. This is
  enforced in the models, not the database.
- **Enumerated columns** (`role`, `kind`, `status`) are limited to the listed values by check
  constraints.
- **Timestamps are `timestamptz`** (`timestamp with time zone`), set app-wide by
  `config/initializers/postgres_timestamptz.rb`, so `t.datetime` and `t.timestamps` create
  them. Postgres normalizes every value to UTC; no time zone is stored per row. Calendar
  dates (lease dates, `effective_on`) are plain `date` columns.
- **Money** is stored as integer minor units (`rent_cents`) alongside an ISO 4217
  `currency` code.

## Planned

- `lease_parties`: joins `users` to `leases`, with each party's role on the lease
  (tenant, co-signer, guarantor). `Lease` already declares `has_many :lease_parties`.

When a migration changes the schema, update this file in the same commit.
