-- Get all messages in a room with sender info
SELECT 
    m.content,
    u.username as sender,
    r.room_name,
    m.created_at
FROM messages m
JOIN users u ON m.sender_id = u.user_id
JOIN rooms r ON m.room_id = r.room_id
WHERE r.room_name = 'general'
ORDER BY m.created_at;

-- Get users permissions
SELECT 
    u.username,
    r.role_name,
    p.permission_name
FROM users u
JOIN roles r ON u.role_id = r.role_id
JOIN user_permissions up ON r.role_id = up.role_id
JOIN permissions p ON up.permission_id = p.permission_id
WHERE u.username = 'alice';

-- Get all rooms a user is member of
SELECT 
    u.username,
    r.room_name
FROM room_members rm
JOIN users u ON rm.user_id = u.user_id
JOIN rooms r ON rm.room_id = r.room_id
WHERE u.username = 'bob';

-- Get all users in a room
SELECT 
    r.room_name,
    u.username,
    ro.role_name
FROM room_members rm
JOIN users u ON rm.user_id = u.user_id
JOIN rooms r ON rm.room_id = r.room_id
JOIN roles ro ON u.role_id = ro.role_id
WHERE r.room_name = 'sys25d';

-- Count messages per user
SELECT 
    u.username,
    COUNT(m.message_id) as total_messages
FROM users u
LEFT JOIN messages m ON u.user_id = m.sender_id
GROUP BY u.username
ORDER BY total_messages DESC;

-- Count members per room
SELECT 
    r.room_name,
    COUNT(rm.user_id) as member_count
FROM rooms r
LEFT JOIN room_members rm ON r.room_id = rm.room_id
GROUP BY r.room_name
ORDER BY member_count DESC;

-- Get users who can delete messages
SELECT 
    u.username,
    r.role_name
FROM users u
JOIN roles r ON u.role_id = r.role_id
JOIN user_permissions up ON r.role_id = up.role_id
JOIN permissions p ON up.permission_id = p.permission_id
WHERE p.permission_name = 'delete_messages';

-- Get room with most messages
SELECT 
    r.room_name,
    COUNT(m.message_id) as message_count
FROM rooms r
LEFT JOIN messages m ON r.room_id = m.room_id
GROUP BY r.room_name
ORDER BY message_count DESC
LIMIT 1;

-- Query using user_activity view
SELECT * FROM user_activity 
ORDER BY message_count DESC;

-- Query using room_statistics view
SELECT * FROM room_statistics
ORDER BY member_count DESC;

-- Query using role_permissions view
SELECT * FROM role_permissions
WHERE role_name = 'moderator';