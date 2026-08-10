-- Use Database
USE StreamingDB;

-- ============================================
-- Project: Movie Streaming Platform Analytics
-- Tool: MySQL
-- ============================================

-- ============================================
-- BASIC ANALYSIS
-- ============================================
SELECT DATABASE();
SHOW TABLES;

DESCRIBE Users;
DESCRIBE Movies;
DESCRIBE Subscriptions;
DESCRIBE Reviews;
DESCRIBE WatchHistory;
DESCRIBE Revenue;

SELECT * FROM Users LIMIT 10;
SELECT * FROM Movies LIMIT 10;
SELECT * FROM WatchHistory LIMIT 10;
SELECT * FROM Subscriptions LIMIT 10;
SELECT * FROM Reviews LIMIT 10;
SELECT * FROM Revenue LIMIT 10;

SELECT COUNT(*) FROM Users;
SELECT COUNT(*) FROM Movies;
SELECT COUNT(*) FROM watchhistory;
SELECT COUNT(*) FROM subscriptions;
SELECT COUNT(*) FROM reviews;
SELECT COUNT(*) FROM revenue;

SELECT MIN(watch_date), MAX(watch_date)
FROM WatchHistory;

-- Movies by Genre
SELECT genre, COUNT(*) AS total_movies
FROM Movies
GROUP BY genre
ORDER BY total_movies DESC;

-- Users by Subscription Type
SELECT plan_type, COUNT(DISTINCT user_id) AS total_users
FROM Subscriptions
GROUP BY plan_type
ORDER BY total_users DESC;

-- Average Movie Duration by Genre
SELECT genre,AVG(duration) AS avg_duration
FROM Movies
GROUP BY genre;

-- Total Revenue by Payment Method
SELECT method,SUM(amount) AS total_revenue
FROM Revenue
GROUP BY method;

-- ============================================
-- INTERMEDIATE ANALYSIS
-- ============================================

-- Genre-wise Watch Time
SELECT m.genre,SUM(w.watch_duration) AS total_watch_time
FROM WatchHistory w
JOIN Movies m ON w.movie_id = m.movie_id
GROUP BY m.genre
ORDER BY total_watch_time DESC;

-- Churn Segmentation
SELECT u.user_id,u.username,MAX(w.watch_date) AS last_watch_date,
CASE 
WHEN MAX(w.watch_date) IS NULL THEN 'No Activity'
WHEN MAX(w.watch_date) < NOW() - INTERVAL 30 DAY THEN 'Churn Risk'
ELSE 'Active'
END AS user_status
FROM Users u
LEFT JOIN WatchHistory w ON u.user_id = w.user_id
GROUP BY u.user_id, u.username;

-- User Engagement Levels
SELECT user_id,SUM(watch_duration) AS total_watch_time,COUNT(watch_id) AS total_sessions,
CASE 
WHEN SUM(watch_duration) > 1000 THEN 'High'
WHEN SUM(watch_duration) BETWEEN 500 AND 1000 THEN 'Medium'
ELSE 'Low'
END AS engagement_level
FROM WatchHistory
GROUP BY user_id
ORDER BY total_watch_time DESC;

-- ============================================
-- ADVANCED ANALYSIS
-- ============================================

-- Movie Ranking based on Watch Time
SELECT m.title,SUM(w.watch_duration) AS total_watch_time,
RANK() OVER (ORDER BY SUM(w.watch_duration) DESC) AS movie_rank
FROM Movies m
JOIN WatchHistory w ON m.movie_id = w.movie_id
GROUP BY m.title;

-- Monthly Watch Trends
SELECT YEAR(watch_date) AS year,MONTH(watch_date) AS month,COUNT(*) AS total_views
FROM WatchHistory
GROUP BY year, month
ORDER BY year, month;

-- Engagement Score Function
DELIMITER //

CREATE FUNCTION GetEngagementLevel(total_watch INT)
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    DECLARE level VARCHAR(10);

    IF total_watch > 1000 THEN
        SET level = 'High';
    ELSEIF total_watch >= 500 THEN
        SET level = 'Medium';
    ELSE
        SET level = 'Low';
    END IF;

    RETURN level;
END //

DELIMITER ;

-- Engagement Score using Function
SELECT user_id,SUM(watch_duration) AS total_watch,GetEngagementLevel(SUM(watch_duration)) AS engagement_level
FROM WatchHistory
GROUP BY user_id;

-- ============================================
-- FINAL INSIGHTS
-- ============================================

-- Trending Movies Insight:
-- Movies with highest total watch time and top ranks are the most popular on the platform.
-- These movies can be recommended to new users to increase engagement.
-- High-performing genres (like Action/Drama) indicate audience preference trends.

-- Churn Risk Insight:
-- Users with no activity in the last 30 days are identified as churn risk.
-- Users with no watch history are completely inactive.
-- These users can be targeted with offers, notifications, or personalized recommendations.

-- Engagement Insight:
-- Users are segmented into High, Medium, and Low engagement based on watch duration.
-- High engagement users are loyal and contribute most to platform activity.
-- Low engagement users may require personalized content to improve retention.

-- Monthly Trends Insight:
-- Certain months show higher watch activity, indicating seasonal trends.
-- These periods can be used for marketing campaigns or content releases.

