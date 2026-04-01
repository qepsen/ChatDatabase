# ChatDatabase

Database for a Socket.IO chat application using PostgreSQL and MongoDB.

## How to Run

### PostgreSQL

```bash
psql -U postgres
CREATE DATABASE chat_db;
\c chat_db
\i PostgreSQL/schema.sql
\i PostgreSQL/seed.sql
\i PostgreSQL/queries.sql
```

### MongoDB 

```bash
mongosh
load("MongoDB/mongodb-setup.js")
```

## PostgreSQL Database

### Tables

- **roles** - User roles with hierarchy
- **users** - User accounts
- **rooms** - Chat rooms
- **room_members** - N:N relationship
- **messages** - Chat messages
- **permissions** - System permissions
- **user_permissions** - N:N relationship

### Views

- **user_activity** - Message count per user
- **room_statistics** - Members and messages per room
- **role_permissions** - Permissions per role

## MongoDB Database

### Collections

- **chat_logs** - Event logging
- **user_sessions** - Active sessions

## Design Analysis

### Integrity vs Flexibility

**PostgreSQL:** Strong integrity with foreign keys and constraints. All data must follow the schema. Used for users, messages, and permissions.

**MongoDB:** Flexible schema without constraints. Easy to add new fields. Used for logs and session tracking.

### Duplication and Cost

**PostgreSQL (normalized):**
- Username stored once
- Requires JOIN to fetch (slower)
- Update once: `UPDATE users SET username = 'new'`

**MongoDB (duplicated):**
- Username in every log entry
- No JOIN needed (faster)
- Update many: `updateMany({ user_id: 1 }, { username: 'new' })`


### Queries and Version Development

**PostgreSQL:**
```sql
-- Adding feature: ALTER TABLE messages ADD COLUMN edited_at TIMESTAMP;
-- Old queries still work
```

**MongoDB:**
```javascript
// Adding feature: { message: "Hi", edited_at: new Date() }
// Old documents lack the field, code must handle both cases
```

PostgreSQL ensures consistency across versions. MongoDB allows fast feature changes without migrations.
