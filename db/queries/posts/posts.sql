-- name: SearchPublishedPosts :many
SELECT
    posts.id,
    posts.slug,
    posts.title,
    posts.excerpt,
    posts.published_at
FROM posts
WHERE posts.status = 'PUBLISHED'
    AND (
        sqlc.narg('tag_slug') IS NULL
        OR EXISTS (
            SELECT 1
            FROM post_tags
            JOIN tags ON tags.id = post_tags.tag_id
            WHERE post_tags.post_id = posts.id
                AND tags.slug = sqlc.narg('tag_slug')
        )
    )
    AND (
        sqlc.narg('published_from') IS NULL
        OR posts.published_at >= sqlc.narg('published_from')
    )
    AND (
        sqlc.narg('published_before') IS NULL
        OR posts.published_at < sqlc.narg('published_before')
    )
ORDER BY posts.published_at DESC, posts.id DESC
LIMIT sqlc.arg('limit') OFFSET sqlc.arg('offset');

-- name: SearchAdminPosts :many
SELECT
    posts.id,
    posts.slug,
    posts.title,
    posts.excerpt,
    posts.status,
    posts.created_at,
    posts.updated_at,
    posts.published_at
FROM posts
WHERE (
        sqlc.narg('status') IS NULL
        OR posts.status = sqlc.narg('status')
    )
    AND (
        sqlc.narg('tag_slug') IS NULL
        OR EXISTS (
            SELECT 1
            FROM post_tags
            JOIN tags ON tags.id = post_tags.tag_id
            WHERE post_tags.post_id = posts.id
                AND tags.slug = sqlc.narg('tag_slug')
        )
    )
    AND (
        sqlc.narg('published_from') IS NULL
        OR posts.published_at >= sqlc.narg('published_from')
    )
    AND (
        sqlc.narg('published_before') IS NULL
        OR posts.published_at < sqlc.narg('published_before')
    )
ORDER BY posts.created_at DESC, posts.id DESC
LIMIT sqlc.arg('limit') OFFSET sqlc.arg('offset');

-- name: CreateDraftPost :execrows
INSERT INTO posts (id, slug, title, excerpt, content, status)
VALUES (
    sqlc.arg('id'),
    sqlc.arg('slug'),
    sqlc.arg('title'),
    sqlc.arg('excerpt'),
    sqlc.arg('content'),
    'DRAFT'
);

-- name: AddTagToPost :execrows
INSERT INTO post_tags (post_id, tag_id)
VALUES (sqlc.arg('post_id'), sqlc.arg('tag_id'));

-- name: PublishDraft :execrows
UPDATE posts
SET
    status = 'PUBLISHED',
    published_at = CURRENT_TIMESTAMP,
    updated_at = CURRENT_TIMESTAMP
WHERE posts.id = sqlc.arg('id')
    AND posts.status = 'DRAFT';

-- name: UpdatePost :execrows
UPDATE posts
SET
    slug = sqlc.arg('slug'),
    title = sqlc.arg('title'),
    excerpt = sqlc.arg('excerpt'),
    content = sqlc.arg('content'),
    updated_at = CURRENT_TIMESTAMP
WHERE posts.id = sqlc.arg('id')
    AND posts.status <> 'DELETED';

-- name: DeletePostTagsForPost :execrows
DELETE FROM post_tags
WHERE post_id = sqlc.arg('post_id');

-- name: PausePost :execrows
UPDATE posts
SET
    status = 'PAUSED',
    updated_at = CURRENT_TIMESTAMP
WHERE posts.id = sqlc.arg('id')
    AND posts.status = 'PUBLISHED';

-- name: UnpausePost :execrows
UPDATE posts
SET
    status = 'PUBLISHED',
    updated_at = CURRENT_TIMESTAMP
WHERE posts.id = sqlc.arg('id')
    AND posts.status = 'PAUSED';

-- name: SearchPostByKeywords :many
SELECT
    posts.id,
    posts.slug,
    posts.title,
    posts.excerpt,
    posts.published_at
FROM posts_fts(CAST(sqlc.arg('keywords') AS TEXT))
JOIN posts ON posts.id = posts_fts.post_id
WHERE posts.status = 'PUBLISHED'
    AND (
        sqlc.narg('tag_slug') IS NULL
        OR EXISTS (
            SELECT 1
            FROM post_tags
            JOIN tags ON tags.id = post_tags.tag_id
            WHERE post_tags.post_id = posts.id
                AND tags.slug = sqlc.narg('tag_slug')
        )
    )
    AND (
        sqlc.narg('published_from') IS NULL
        OR posts.published_at >= sqlc.narg('published_from')
    )
    AND (
        sqlc.narg('published_before') IS NULL
        OR posts.published_at < sqlc.narg('published_before')
    )
ORDER BY bm25(posts_fts), posts.published_at DESC, posts.id DESC
LIMIT sqlc.arg('limit') OFFSET sqlc.arg('offset');
