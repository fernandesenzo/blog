-- +goose Up
CREATE VIRTUAL TABLE posts_fts USING fts5(
    post_id UNINDEXED,
    title,
    excerpt,
    content
);

INSERT INTO posts_fts (post_id, title, excerpt, content)
SELECT id, title, excerpt, content
FROM posts;

-- +goose StatementBegin
CREATE TRIGGER posts_fts_after_insert
AFTER INSERT ON posts
BEGIN
    INSERT INTO posts_fts (post_id, title, excerpt, content)
    VALUES (new.id, new.title, new.excerpt, new.content);
END;
-- +goose StatementEnd

-- +goose StatementBegin
CREATE TRIGGER posts_fts_after_delete
AFTER DELETE ON posts
BEGIN
    DELETE FROM posts_fts
    WHERE post_id = old.id;
END;
-- +goose StatementEnd

-- +goose StatementBegin
CREATE TRIGGER posts_fts_after_update
AFTER UPDATE OF title, excerpt, content ON posts
BEGIN
    DELETE FROM posts_fts
    WHERE post_id = old.id;

    INSERT INTO posts_fts (post_id, title, excerpt, content)
    VALUES (new.id, new.title, new.excerpt, new.content);
END;
-- +goose StatementEnd
