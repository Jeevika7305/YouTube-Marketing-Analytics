CREATE DATABASE YouTubeMarketingAnalytics;
go

USE YouTubeMarketingAnalytics;
GO



CREATE TABLE channel_statistics
(
    channel_id VARCHAR(50) PRIMARY KEY,

    channel_name VARCHAR(255) NOT NULL,

    country_code CHAR(2),

    country_name VARCHAR(100),

    published_at DATETIME2,

    custom_url VARCHAR(100),

    subscribers BIGINT NOT NULL CHECK (subscribers >= 0),

    total_views BIGINT NOT NULL CHECK (total_views >= 0),

    total_videos INT NOT NULL CHECK (total_videos >= 0),

    uploads_playlist VARCHAR(50)
);

CREATE TABLE video_statistics
(
    video_id VARCHAR(20) PRIMARY KEY,

    channel_id VARCHAR(50) NOT NULL,

    channel_name VARCHAR(255) NOT NULL,

    video_title VARCHAR(500) NOT NULL,

    published_date DATETIME2,

    category_id INT,

    view_count BIGINT
        CHECK (view_count >= 0),

    like_count BIGINT
        CHECK (like_count >= 0),

    comment_count BIGINT
        CHECK (comment_count >= 0),

    duration_seconds INT
        CHECK (duration_seconds >= 0),

    CONSTRAINT FK_video_channel
        FOREIGN KEY (channel_id)
        REFERENCES channel_statistics(channel_id)
);



ALTER TABLE channel_statistics
ALTER COLUMN country_code VARCHAR(20);

BULK INSERT dbo.channel_statistics
FROM 'C:\SQL_Imports\channel_statistics_cleaned2.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    CODEPAGE = '65001'
);


BULK INSERT dbo.video_statistics
FROM 'C:\SQL_Imports\video_statistics_cleaned3.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    CODEPAGE = '65001'
);

CREATE TABLE video_categories
(
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

insert into video_categories(category_id,category_name)
values
    (1,'Film&Animation'),
    (2,'Autos & Vehicles'),
    (10,'Music'),
    (15,'Pets & Animals'),
    (17,'Sports'),
    (19,'Travels & Events'),
    (20,'Gaming'),
    (22,'People & Blogs'),
    (23,'Comedy'),
    (24,'Entertainment'),
    (25,'News & Politics'),
    (26,'Howto & Style'),
    (27,'Education'),
    (28,'Science & Technology'),
    (29,'Nonprofits & Activism');