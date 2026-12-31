USE SupportDB;

-- 1. Count all tickets
SELECT COUNT(*) AS ticket_count
FROM ticket;

-- 2. Count open tickets
SELECT COUNT(*) AS open_ticket_count
FROM ticket
WHERE status = 'Open';

-- 3. Count different requesters
SELECT COUNT(DISTINCT requester_id) AS requester_count
FROM ticket;

-- 4. Tickets per category
SELECT category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id;

-- 5. Lowest and highest tag used
SELECT MIN(tag_id) AS min_tag_id, MAX(tag_id) AS max_tag_id
FROM ticket_tag;

-- 6. Tickets with more than one tag
SELECT ticket_id, COUNT(*) AS tag_count
FROM ticket_tag
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY ticket_id;

-- 7. Open tickets per category (WHERE filters rows)
SELECT category_id, COUNT(*) AS ticket_count
FROM ticket
WHERE status = 'Open'
GROUP BY category_id
ORDER BY category_id;

-- 8. Categories with more than one ticket (HAVING filters groups)
SELECT category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
HAVING COUNT(*) > 1
ORDER BY category_id;

-- 9. Order by the alias
SELECT category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id;

-- 10a. Filter in WHERE: category 2 only
SELECT c.category_id, COUNT(t.ticket_id) AS open_ticket_count
FROM ticket_category c
LEFT JOIN ticket t ON t.category_id = c.category_id
WHERE t.status = 'Open'
GROUP BY c.category_id
ORDER BY c.category_id;

-- 10b. Filter in ON: categories 1 to 4
SELECT c.category_id, COUNT(t.ticket_id) AS open_ticket_count
FROM ticket_category c
LEFT JOIN ticket t ON t.category_id = c.category_id AND t.status = 'Open'
GROUP BY c.category_id
ORDER BY c.category_id;

-- 11. Top two categories (SQL Server uses TOP)
SELECT TOP 2 category_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY category_id
ORDER BY ticket_count DESC, category_id;

-- 12. Corrected query
-- Wrong: WHERE ticket_count > 1  (the alias and the count do not exist yet)
SELECT c.category_id, COUNT(*) AS ticket_count
FROM ticket_category c
JOIN ticket t ON t.category_id = c.category_id
GROUP BY c.category_id
HAVING COUNT(*) > 1;