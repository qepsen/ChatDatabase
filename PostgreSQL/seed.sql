-- Insert roles with hierarchy
INSERT INTO roles (role_name, description) VALUES
('member', 'Basic user'),
('moderator', 'Can moderate content'),
('admin', 'Can manage users'),
('owner', 'Full system access');

-- Create hierarchy for member
UPDATE roles SET parent_role_id = (SELECT role_id FROM roles WHERE role_name = 'member') 
WHERE role_name = 'moderator';

UPDATE roles SET parent_role_id = (SELECT role_id FROM roles WHERE role_name = 'moderator') 
WHERE role_name = 'admin';

UPDATE roles SET parent_role_id = (SELECT role_id FROM roles WHERE role_name = 'admin') 
WHERE role_name = 'owner';

-- Insert permissions
INSERT INTO permissions (permission_name) VALUES
('send_messages'),
('delete_messages'),
('manage_users'),
('create_rooms');

-- Assign permissions to roles
INSERT INTO user_permissions (role_id, permission_id) 
VALUES (
    (SELECT role_id FROM roles WHERE role_name = 'member'),
    (SELECT permission_id FROM permissions WHERE permission_name = 'send_messages')
);

-- Moderator send + delete messages
INSERT INTO user_permissions (role_id, permission_id) 
VALUES 
    ((SELECT role_id FROM roles WHERE role_name = 'moderator'),
     (SELECT permission_id FROM permissions WHERE permission_name = 'send_messages')),
    ((SELECT role_id FROM roles WHERE role_name = 'moderator'),
     (SELECT permission_id FROM permissions WHERE permission_name = 'delete_messages'));

-- Admin send, delete, manage users, create rooms
INSERT INTO user_permissions (role_id, permission_id) 
SELECT r.role_id, p.permission_id 
FROM roles r, permissions p 
WHERE r.role_name = 'admin';

-- Owner all permissions
INSERT INTO user_permissions (role_id, permission_id) 
SELECT r.role_id, p.permission_id 
FROM roles r, permissions p 
WHERE r.role_name = 'owner';

-- Insert users
INSERT INTO users (username, role_id) VALUES
('alice', (SELECT role_id FROM roles WHERE role_name = 'owner')),
('bob', (SELECT role_id FROM roles WHERE role_name = 'admin')),
('charlie', (SELECT role_id FROM roles WHERE role_name = 'moderator')),
('diana', (SELECT role_id FROM roles WHERE role_name = 'member')),
('eve', (SELECT role_id FROM roles WHERE role_name = 'member')),
('frank', (SELECT role_id FROM roles WHERE role_name = 'member'));

-- Insert rooms
INSERT INTO rooms (room_name, created_by) VALUES
('general', 1),
('random', 1),
('tech-talk', 2);

-- Add users to rooms
INSERT INTO room_members (room_id, user_id) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6),
(2, 1), (2, 2), (2, 4), (2, 5),
(3, 1), (3, 2), (3, 3);

-- Insert messages
INSERT INTO messages (content, sender_id, room_id) VALUES
('Welcome to the chat!', 1, 1),
('Thanks Alice!', 2, 1),
('Hey everyone!', 4, 1),
('How is everyone doing?', 3, 1),
('Working on a project', 5, 1),
('Let''s discuss databases', 2, 3),
('PostgreSQL is great', 3, 3),
('Anyone here?', 4, 2),
('Yes I am here', 5, 2),
('What''s the plan?', 2, 1);