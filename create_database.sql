/****** Object:  Database [Greek_Airbnb]    Script Date: 9/3/2026 6:49:26 μμ ******/
CREATE DATABASE Greek_Airbnb;

USE [Greek_Airbnb]

/****** Object:  Table [dbo].[calendar]    Script Date: 9/3/2026 6:49:26 μμ ******/
CREATE TABLE calendar (
    listing_id BIGINT,
    date DATE NOT NULL,
    available BIT NOT NULL,
    price NVARCHAR(50),
    adjusted_price NVARCHAR(50),
    minimum_nights INT,
    maximum_nights INT,

    CONSTRAINT FK_calendar_listings
    FOREIGN KEY (listing_id) REFERENCES listings(id)
);
GO
/****** Object:  Table [dbo].[listings]    Script Date: 9/3/2026 6:49:26 μμ ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE listings (
    id BIGINT NOT NULL,
    listing_url NVARCHAR(50),
    scrape_id NVARCHAR(MAX),
    last_scraped DATE,
    source NVARCHAR(50),
    name NVARCHAR(100),
    description NVARCHAR(1050),
    host_id INT,
    host_name NVARCHAR(50),
    host_since DATE,
    host_is_superhost BIT,
    neighbourhood_cleansed NVARCHAR(50),
    property_type NVARCHAR(50),
    room_type NVARCHAR(50),
    price NVARCHAR(50),
    host_has_profile_pic BIT,

    CONSTRAINT pk_listings PRIMARY KEY (id)
);

GO
/****** Object:  Table [dbo].[reviews]    Script Date: 9/3/2026 6:49:26 μμ ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE reviews (
    id BIGINT NOT NULL,
    listing_id BIGINT,
    date DATE NOT NULL,
    reviewer_id INT NOT NULL,
    reviewer_name NVARCHAR(50),
    comments NVARCHAR(MAX),

    CONSTRAINT pk_reviews PRIMARY KEY (id),

    CONSTRAINT FK_reviews_listings 
    FOREIGN KEY (listing_id) REFERENCES listings(id)
);


SELECT id, COUNT(*)
FROM listings
GROUP BY id
HAVING COUNT(*) > 1;

SELECT id, COUNT(*)
FROM reviews
GROUP BY id
HAVING COUNT(*) > 1;

WITH CTE AS (
SELECT
id,
ROW_NUMBER() OVER (PARTITION BY id ORDER BY id) AS RowNum
FROM listings
)
DELETE FROM listings
WHERE id IN (
SELECT id
FROM CTE
WHERE RowNum > 1
);

WITH CTE AS (
SELECT
id,
ROW_NUMBER() OVER (PARTITION BY id ORDER BY id) AS RowNum
FROM reviews
)
DELETE FROM reviews
WHERE id IN (
SELECT id
FROM CTE
WHERE RowNum > 1
);