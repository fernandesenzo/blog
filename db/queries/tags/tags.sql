-- name: ListTags :many
SELECT
    tags.id,
    tags.slug,
    tags.name,
    tags.description
FROM tags
ORDER BY tags.name, tags.id;
