-- Document Management: Aggregation and Execution Order task
USE DocumentDB;

-- 1. Count all documents
SELECT COUNT(*) AS document_count
FROM document;

-- 2. Documents that have a version
SELECT COUNT(*) AS document_count
FROM document
WHERE current_version_no > 0;

-- 3. Count different creators
SELECT COUNT(DISTINCT created_by) AS creator_count
FROM document;

-- 4. Documents per folder
SELECT folder_id, COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count, folder_id;

-- 5a. MIN and MAX current version
SELECT MIN(current_version_no) AS min_version, MAX(current_version_no) AS max_version
FROM document;

-- 5b. Average version overall (* 1.0 keeps the decimals)
SELECT CAST(AVG(version_number * 1.0) AS DECIMAL(5,2)) AS average_version
FROM document_version;

-- 5c. Average version per document
SELECT document_id, CAST(AVG(version_number * 1.0) AS DECIMAL(5,2)) AS average_version
FROM document_version
GROUP BY document_id
ORDER BY document_id;

-- 6. Average version above 1
SELECT document_id, CAST(AVG(version_number * 1.0) AS DECIMAL(5,2)) AS average_version
FROM document_version
GROUP BY document_id
HAVING AVG(version_number * 1.0) > 1
ORDER BY document_id;

-- 7. Versions numbered 2 or higher (WHERE filters rows)
SELECT document_id, COUNT(*) AS version_count
FROM document_version
WHERE version_number >= 2
GROUP BY document_id
ORDER BY document_id;

-- 8. Documents with more than one version (HAVING filters groups)
SELECT document_id, COUNT(*) AS version_count
FROM document_version
GROUP BY document_id
HAVING COUNT(*) > 1
ORDER BY document_id;

-- 9. Order by the alias
SELECT folder_id, COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count DESC, folder_id;

-- 10a. Filter in WHERE: folder 101 only
SELECT f.folder_id, COUNT(d.document_id) AS document_count
FROM folder f
LEFT JOIN document d ON d.folder_id = f.folder_id
WHERE d.title LIKE 'A%'
GROUP BY f.folder_id
ORDER BY f.folder_id;

-- 10b. Filter in ON: folders 100 to 103
SELECT f.folder_id, COUNT(d.document_id) AS document_count
FROM folder f
LEFT JOIN document d ON d.folder_id = f.folder_id AND d.title LIKE 'A%'
GROUP BY f.folder_id
ORDER BY f.folder_id;

-- 11. Top two folders (SQL Server uses TOP)
SELECT TOP 2 folder_id, COUNT(*) AS document_count
FROM document
GROUP BY folder_id
ORDER BY document_count DESC, folder_id;

-- 12. Corrected query
-- Wrong: WHERE document_count > 0  (the alias and the count do not exist yet)
SELECT d.folder_id, COUNT(*) AS document_count
FROM document d
GROUP BY d.folder_id
HAVING COUNT(*) > 0
ORDER BY d.folder_id;