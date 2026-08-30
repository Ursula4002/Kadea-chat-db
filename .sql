
-- 1. CRÉATION DE LA BASE DE DONNÉES

CREATE DATABASE kadea_chat;

--  2. CRÉATION DES TABLES
     
-- 1. Table des utilisateurs

CREATE TABLE users (
    user_id BIGSERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    avatar_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Table des conversations (privées ou de groupe)

CREATE TABLE conversations (
    conversation_id BIGSERIAL PRIMARY KEY,
    type VARCHAR(20) NOT NULL,
    name VARCHAR(100), -- Utile uniquement si type = 'group'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT check_conversation_type CHECK (type IN ('private', 'group')),
    CONSTRAINT check_group_name CHECK (
        (type = 'private' AND name IS NULL) OR 
        (type = 'group' AND name IS NOT NULL)
    )
);

-- 3. Conversation_participants (Table de liaison entre utilisateurs et conversations )

CREATE TABLE conversation_participants (
    participant_id BIGSERIAL PRIMARY KEY,
    conversation_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_participant_conversation 
        FOREIGN KEY (conversation_id) 
        REFERENCES conversations(conversation_id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_participant_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id) 
        ON DELETE CASCADE,
    CONSTRAINT unique_conversation_user UNIQUE (conversation_id, user_id)
);

-- 4. Table des messages

CREATE TABLE messages (
    message_id BIGSERIAL PRIMARY KEY,
    conversation_id BIGINT NOT NULL,
    sender_id BIGINT NOT NULL,
    content TEXT NOT NULL,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_message_conversation 
        FOREIGN KEY (conversation_id) 
        REFERENCES conversations(conversation_id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_message_sender 
        FOREIGN KEY (sender_id) 
        REFERENCES users(user_id) 
        ON DELETE CASCADE,
    CONSTRAINT check_message_not_empty CHECK (length(trim(content)) > 0)
);

-- 5. Table message_status

CREATE TABLE message_status (
    status_id BIGSERIAL PRIMARY KEY,
    message_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'sent',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_status_message 
        FOREIGN KEY (message_id) 
        REFERENCES messages(message_id) 
        ON DELETE CASCADE,
    CONSTRAINT fk_status_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id) 
        ON DELETE CASCADE,
    CONSTRAINT check_status_value CHECK (status IN ('sent', 'delivered', 'read')),
    CONSTRAINT unique_message_user_status UNIQUE (message_id, user_id)
);


--  3. INSERTION DE DONNÉES D'EXEMPLE RÉALISTES

-- Insertion des utilisateurs

INSERT INTO users (username, email, password_hash, avatar_url) VALUES
('alice', 'alice@kadea.co', 'scrypt$N=16384...fakehash1', 'https://example.com/avatars/alice.png'),
('bob', 'bob@kadea.co', 'scrypt$N=16384...fakehash2', 'https://example.com/avatars/bob.png'),
('charlie', 'charlie@kadea.co', 'scrypt$N=16384...fakehash3', 'https://example.com/avatars/charlie.png'),
('diana', 'diana@kadea.cd', 'scrypt$N=16384...fakehash4', 'https://example.com/avatars/diana.png');

-- Insertion des conversations (1 privée, 2 groupe)

INSERT INTO conversations (type, name) VALUES
('private', NULL),
('group', 'Projet Kadea Chat'),
('group', 'Family');

-- Ajout des participants

-- Conversation 1 (Privée) : Alice et Bob

INSERT INTO conversation_participants (conversation_id, user_id)
VALUES
(1, (SELECT user_id FROM users WHERE username = 'alice')),
(1, (SELECT user_id FROM users WHERE username = 'bob'));

-- Conversation 2 : Alice, Bob et Diana

INSERT INTO conversation_participants (conversation_id, user_id)
VALUES
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Projet Kadea Chat'),

    (SELECT user_id
     FROM users
     WHERE username = 'alice')
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Projet Kadea Chat'),

    (SELECT user_id
     FROM users
     WHERE username = 'bob');
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Projet Kadea Chat'),

    (SELECT user_id
     FROM users
     WHERE username = 'diana'
    )
)

-- Conversation 3 : Alice, Bob, Charlie et Diana

INSERT INTO conversation_participants (conversation_id, user_id)
VALUES
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Family'),

    (SELECT user_id
     FROM users
     WHERE username = 'alice')
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Family'),

    (SELECT user_id
     FROM users
     WHERE username = 'bob')
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Family'),

    (SELECT user_id
     FROM users
     WHERE username = 'charlie')
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Family'),

    (SELECT user_id
     FROM users
     WHERE username = 'diana')
);

-- Insertion des messages

-- Messages de la conversation 1

INSERT INTO messages (conversation_id, sender_id, content, sent_at)
VALUES
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Family'),

    (SELECT user_id
     FROM users
     WHERE username = 'alice'),

    'Vous ne devinerez jamais qui je viens de croiser 😭😭😭 !!',
    '2026-06-01 08:30:00'
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Family'),

    (SELECT user_id
     FROM users
     WHERE username = 'bob'),

    'Qui?? 😭😭',
    '2026-06-01 08:32:00'
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Family'),

    (SELECT user_id
     FROM users
     WHERE username = 'alice'),

    'Uncle Drew! 😭',
    '2026-06-01 08:33:00'
);

-- Messages de la conversation 2

INSERT INTO messages (conversation_id, sender_id, content, sent_at)
VALUES
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Projet Kadea Chat'),

    (SELECT user_id
     FROM users
     WHERE username = 'charlie'),

    'Bonjour l''équipe, réunion de pointage prévue à 14h.',
    '2026-06-01 09:00:00'
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Projet Kadea Chat'),

    (SELECT user_id
     FROM users
     WHERE username = 'diana'),

    'C''est bien pris de mon côté pour le design system.',
    '2026-06-01 09:05:00'
),
(
    (SELECT conversation_id
     FROM conversations
     WHERE name = 'Projet Kadea Chat'),

    (SELECT user_id
     FROM users
     WHERE username = 'alice'),

    'Présente également.',
    '2026-06-01 09:10:00'
);

-- Insertion des statuts de messages

INSERT INTO message_status (message_id, user_id, status) VALUES
(1, 2, 'read'),
(2, 1, 'read'),
(4, 1, 'read'),
(4, 2, 'delivered');


-- 4. REQUÊTES SQL DE VÉRIFICATION ET D'EXPLOITATION

-- 1. Afficher tous les utilisateurs

SELECT * FROM users;

-- 2. Afficher toutes les conversations

SELECT * FROM conversations;

-- 3. Afficher les participants d'une conversation (ex: conversation 2)

SELECT p.participant_id, u.username, u.email, p.joined_at 
FROM conversation_participants p
JOIN users u ON p.user_id = u.user_id
JOIN conversations c ON p.conversation_id = c.conversation_id
WHERE c.name = 'Family';

-- 4. Afficher les messages d'une conversation (ex: conversation 1)

SELECT m.message_id, m.sender_id, m.content, m.sent_at 
FROM messages m
JOIN conversations c ON m.conversation_id = c.conversation_id
WHERE c.name = 'Family' 
ORDER BY m.sent_at ASC;

-- 5. Afficher les messages avec le nom de leur auteur

SELECT m.message_id, u.username AS auteur, m.content, m.sent_at 
FROM messages m
JOIN users u ON m.sender_id = u.user_id
ORDER BY m.sent_at ASC;

-- 6. Afficher le dernier message d'une conversation (ex: conversation 2)

SELECT m.message_id, u.username AS auteur, m.content, m.sent_at 
FROM messages m
JOIN users u ON m.sender_id = u.user_id
JOIN conversations c ON m.conversation_id = c.conversation_id
WHERE c.name = 'Projet Kadea Chat'
ORDER BY m.sent_at DESC
LIMIT 1;

-- 7. Afficher les conversations d'un utilisateur (ex: utilisateur ID 1 - Alice)

SELECT c.conversation_id, c.type, c.name, cp.joined_at
FROM conversations c
JOIN conversation_participants cp ON c.conversation_id = cp.conversation_id
JOIN users u ON cp.user_id = u.user_id
WHERE u.username = 'alice';

-- 8. Compter le nombre de messages d'une conversation

SELECT c.conversation_id, c.name, c.type, COUNT(m.message_id) AS total_messages 
FROM conversations c
LEFT JOIN messages m ON c.conversation_id = m.conversation_id
GROUP BY c.conversation_id, c.name, c.type;

-- 9. Rechercher un utilisateur par son email

SELECT * FROM users 
WHERE email = 'alice@kadea.co';

-- 10. Rechercher les messages d'un utilisateur (ex: utilisateur ID 1)

SELECT m.message_id, m.conversation_id, m.content, m.sent_at 
FROM messages m
JOIN users u ON m.sender_id = u.user_id
WHERE u.username = 'alice'
ORDER BY m.sent_at DESC;

