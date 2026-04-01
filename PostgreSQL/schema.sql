DROP TABLE IF EXISTS user_permissions CASCADE;
DROP TABLE IF EXISTS permissions CASCADE;
DROP TABLE IF EXISTS messages CASCADE;
DROP TABLE IF EXISTS room_members CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS rooms CASCADE;
DROP TABLE IF EXISTS roles CASCADE;

-- Roles table with recursive hierarchy
CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    parent_role_id INTEGER REFERENCES roles(role_id) ON DELETE SET NULL,
    description TEXT,
    CHECK (role_name IN ('owner', 'admin', 'moderator', 'member'))
);

-- Users table
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    role_id INTEGER NOT NULL REFERENCES roles(role_id) ON DELETE RESTRICT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (username != '')
);

-- Rooms table
CREATE TABLE rooms (
    room_id SERIAL PRIMARY KEY,
    room_name VARCHAR(100) NOT NULL UNIQUE,
    created_by INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    CHECK (room_name != '')
);

-- Room members 
CREATE TABLE room_members (
    room_id INTEGER NOT NULL REFERENCES rooms(room_id) ON DELETE CASCADE,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    PRIMARY KEY (room_id, user_id)
);

-- Messages table
CREATE TABLE messages (
    message_id SERIAL PRIMARY KEY,
    content TEXT NOT NULL,
    sender_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    room_id INTEGER NOT NULL REFERENCES rooms(room_id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (content != '')
);

-- Permissions table
CREATE TABLE permissions (
    permission_id SERIAL PRIMARY KEY,
    permission_name VARCHAR(100) NOT NULL UNIQUE,
    CHECK (permission_name IN ('send_messages', 'delete_messages', 'manage_users', 'create_rooms'))
);

-- User permissions 
CREATE TABLE user_permissions (
    role_id INTEGER NOT NULL REFERENCES roles(role_id) ON DELETE CASCADE,
    permission_id INTEGER NOT NULL REFERENCES permissions(permission_id) ON DELETE CASCADE,
    PRIMARY KEY (role_id, permission_id)
);

-- Views

-- View 1 User message count
CREATE VIEW user_activity AS
SELECT 
    u.username,
    r.role_name,
    COUNT(m.message_id) as message_count
FROM users u
LEFT JOIN roles r ON u.role_id = r.role_id
LEFT JOIN messages m ON u.user_id = m.sender_id
GROUP BY u.username, r.role_name;

-- View 2 Room statistics
CREATE VIEW room_statistics AS
SELECT 
    ro.room_name,
    COUNT(DISTINCT rm.user_id) as member_count,
    COUNT(DISTINCT m.message_id) as message_count
FROM rooms ro
LEFT JOIN room_members rm ON ro.room_id = rm.room_id
LEFT JOIN messages m ON ro.room_id = m.room_id
GROUP BY ro.room_name;

-- View 3 Role permissions
CREATE VIEW role_permissions AS
SELECT 
    r.role_name,
    p.permission_name
FROM roles r
LEFT JOIN user_permissions up ON r.role_id = up.role_id
LEFT JOIN permissions p ON up.permission_id = p.permission_id;