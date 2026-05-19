 DROP DATABASE IF EXISTS twitter_db;
CREATE DATABASE twitter_db;
USE twitter_db;
DROP TABLE IF EXISTS likes;
DROP TABLE IF EXISTS follows;
DROP TABLE IF EXISTS tweets;
DROP TABLE IF EXISTS profiles;
DROP TABLE IF EXISTS users; 
CREATE TABLE users (
    user_id       INT          AUTO_INCREMENT PRIMARY KEY,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password_hash BINARY(64)   NOT NULL,
    created_at    DATETIME     DEFAULT NOW()
);
CREATE TABLE profiles (
    profile_id  INT         AUTO_INCREMENT PRIMARY KEY,
    user_id     INT         NOT NULL UNIQUE,
    username    VARCHAR(50) NOT NULL UNIQUE,
    bio         VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE tweets (
    tweet_id   INT          AUTO_INCREMENT PRIMARY KEY,
    user_id    INT          NOT NULL,
    content    VARCHAR(280) NOT NULL,
    created_at DATETIME     DEFAULT NOW(),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE follows (
    follower_id  INT      NOT NULL,
    following_id INT      NOT NULL,
    created_at   DATETIME DEFAULT NOW(),
    PRIMARY KEY (follower_id, following_id),
    FOREIGN KEY (follower_id)  REFERENCES users(user_id),
    FOREIGN KEY (following_id) REFERENCES users(user_id)
);
CREATE TABLE likes (
    user_id    INT      NOT NULL,
    tweet_id   INT      NOT NULL,
    created_at DATETIME DEFAULT NOW(),
    PRIMARY KEY (user_id, tweet_id),
    FOREIGN KEY (user_id)  REFERENCES users(user_id),
    FOREIGN KEY (tweet_id) REFERENCES tweets(tweet_id)
);
INSERT INTO users (email, password_hash)
VALUES 
    ('gemma@gmail.com', SHA2('gemma123', 256)),
    ('sara@gmail.com',   SHA2('sara456', 256)),
    ('ahmad@gmail.com',  SHA2('ahmad789', 256)),
    ('lina@gmail.com',   SHA2('lina321', 256)),
    ('omar@gmail.com',   SHA2('omar654', 256));
INSERT INTO profiles (user_id, username, bio)
VALUES 
    (1, 'gemma',  'AI & ML enthusiast 🤖'),
    (2, 'sara',   'Software developer 💻'),
    (3, 'ahmad',  'Tech lover 🚀'),
    (4, 'lina',   'Data scientist 📊'),
    (5, 'omar',   'Cybersecurity expert 🔐');
INSERT INTO tweets (user_id, content)
VALUES 
    (1, 'AI is changing the world! 🤖'),
    (1, 'MySQL is awesome for big projects!'),
    (2, 'Just deployed my first app 🚀'),
    (2, 'Clean code is happy code 💻'),
    (3, 'Machine learning is the future!'),
    (3, 'Working on a new project today'),
    (4, 'Data is the new oil 📊'),
    (4, 'Python + SQL = perfect combo'),
    (5, 'Stay safe online! 🔐'),
    (5, 'Cybersecurity matters more than ever');
INSERT INTO follows (follower_id, following_id)
VALUES 
    (1, 2),
    (1, 3),
    (2, 1),
    (3, 1),
    (3, 4),
    (4, 5),
    (5, 1),
    (5, 2);
INSERT INTO likes (user_id, tweet_id)
VALUES 
    (1, 3),
    (1, 5),
    (2, 1),
    (2, 7),
    (3, 2),
    (3, 9),
    (4, 1),
    (4, 6),
    (5, 4),
    (5, 8);
    SELECT * FROM users;
SELECT * FROM profiles;
SELECT * FROM tweets;
SELECT * FROM follows;
SELECT * FROM likes; 

DELIMITER $$

CREATE PROCEDURE createAccount(
    IN p_email    VARCHAR(100),
    IN p_password VARCHAR(100),
    IN p_username VARCHAR(50),
    IN p_bio      VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

        INSERT INTO users (email, password_hash)
        VALUES (p_email, SHA2(p_password, 256));

        INSERT INTO profiles (user_id, username, bio)
        VALUES (LAST_INSERT_ID(), p_username, p_bio);

    COMMIT;
END$$
DELIMITER ;
 SELECT * FROM users;
SELECT * FROM profiles;
CALL createAccount('nour@gmail.com', 'nour123', 'nour', 'Designer 🎨');
SELECT * FROM users;
SELECT * FROM profiles;
DELIMITER $$

CREATE PROCEDURE User_Follow(
    IN p_follower  VARCHAR(50),
    IN p_following VARCHAR(50)
)
BEGIN
    DECLARE v_follower_id  INT;
    DECLARE v_following_id INT;

    SELECT user_id INTO v_follower_id
    FROM profiles
    WHERE username = p_follower;

    SELECT user_id INTO v_following_id
    FROM profiles
    WHERE username = p_following;

    INSERT INTO follows (follower_id, following_id)
    VALUES (v_follower_id, v_following_id);
END$$

DELIMITER ;
SELECT p.username, COUNT(t.tweet_id)
FROM users u 
JOIN profiles p ON u.user_id = p.user
JOIN tweets t ON u.user_id = t.user
WHERE p.username = 'gemma'
GROUP BY p.username;

