-- name: CreateAdminUser :execrows
INSERT INTO users (id, password_hash)
VALUES (1, sqlc.arg('password_hash'))
ON CONFLICT (id) DO NOTHING;

-- name: GetAdminPasswordHash :one
SELECT password_hash
FROM users
WHERE id = 1;
