db.chat_logs.drop();
db.user_sessions.drop();

//chat_logs

db.createCollection("chat_logs");

//indexes
db.chat_logs.createIndex({ "timestamp": -1 });
db.chat_logs.createIndex({ "user_id": 1 });

// Sample data
db.chat_logs.insertMany([
  {
    event_type: "user_joined",
    timestamp: new Date("2024-01-15T10:00:00Z"),
    user_id: 1,
    username: "alice",
    room_id: 1,
    room_name: "general"
  },
  {
    event_type: "message_sent",
    timestamp: new Date("2024-01-15T10:05:00Z"),
    user_id: 1,
    username: "alice",
    room_id: 1,
    room_name: "general",
    message: "Welcome to the chat!"
  },
  {
    event_type: "user_joined",
    timestamp: new Date("2024-01-15T10:10:00Z"),
    user_id: 2,
    username: "bob",
    room_id: 1,
    room_name: "general"
  },
  {
    event_type: "message_sent",
    timestamp: new Date("2024-01-15T10:15:00Z"),
    user_id: 2,
    username: "bob",
    room_id: 1,
    room_name: "general",
    message: "Thanks Alice!"
  },
  {
    event_type: "message_sent",
    timestamp: new Date("2024-01-15T11:00:00Z"),
    user_id: 4,
    username: "diana",
    room_id: 1,
    room_name: "general",
    message: "Hey everyone!"
  }
]);

// user_sessions

db.createCollection("user_sessions");

// indexes
db.user_sessions.createIndex({ "user_id": 1 });
db.user_sessions.createIndex({ "is_active": 1 });

// sample data
db.user_sessions.insertMany([
  {
    user_id: 1,
    username: "alice",
    session_start: new Date("2024-01-15T09:00:00Z"),
    is_active: true,
    messages_sent: 5
  },
  {
    user_id: 2,
    username: "bob",
    session_start: new Date("2024-01-15T10:00:00Z"),
    is_active: true,
    messages_sent: 3
  },
  {
    user_id: 3,
    username: "charlie",
    session_start: new Date("2024-01-15T08:00:00Z"),
    is_active: false,
    messages_sent: 2
  }
]);

// Queries

print("\n=== Query 1: Get all events for a user ===");
db.chat_logs.find({ user_id: 1 }).sort({ timestamp: -1 });

print("\n=== Query 2: Get active user sessions ===");
db.user_sessions.find({ is_active: true });

print("\n=== Indexes created ===");
db.chat_logs.getIndexes();
db.user_sessions.getIndexes();