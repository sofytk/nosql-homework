-- TODO: Implementation
-- №1
CREATE TABLE posts_by_user (
  user_id INT,
  created_at TIMESTAMP,
  post_id INT,
  content TEXT,
  PRIMARY KEY (user_id, created_at)
) WITH CLUSTERING ORDER BY (created_at DESC);

SELECT post_id, content, created_at
FROM posts_by_user
WHERE user_id = ?;

-- №2
CREATE TABLE posts_by_user_with_username (
  user_id INT,
  created_at TIMESTAMP,
  post_id INT,
  content TEXT,
  username TEXT,
  PRIMARY KEY (user_id, created_at)
) WITH CLUSTERING ORDER BY (created_at DESC);

SELECT post_id, content, created_at, username
FROM posts_by_user_with_username
WHERE user_id = ?
LIMIT 1;

-- №3
-- Используем таблицу из №1
SELECT post_id, content, created_at
FROM posts_by_user
WHERE user_id = ?
  AND created_at > ?;

-- №4
CREATE TABLE posts_by_topic_day (
  topic_id INT,
  day DATE,
  created_at TIMESTAMP,
  post_id INT,
  user_id INT,
  username TEXT,
  PRIMARY KEY ((topic_id, day), created_at)
) WITH CLUSTERING ORDER BY (created_at DESC);

SELECT user_id, username, post_id, created_at
FROM posts_by_topic_day
WHERE topic_id = ?
  AND day = ?;


