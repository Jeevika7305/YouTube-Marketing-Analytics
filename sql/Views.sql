--channel_info

create view channel_info as
select 
	channel_id,
	channel_name,
	subscribers,
	total_views,
	total_videos,
	country_code,
	country_name,
	published_at
from channel_statistics;

--average views per video

create  view vw_avg_views as
select 
	channel_name,
	AVG(view_count) as avg_views
from video_statistics
group by channel_name;

--channel_engagement
create view vw_engagement_rate as
select 
	channel_name,
	cast(cast((sum(like_count)+sum(comment_count)) as decimal(10,2))/(sum(view_count)) *100 as decimal(10,2)) as engagemnet_rate
from video_statistics
group by channel_name;

--vw_viral_rate
create view vw_viral_rate as
WITH TotalVideos AS
(
    SELECT
        channel_name,
        COUNT(video_id) AS total_videos
    FROM video_statistics
    GROUP BY channel_name
),
VideosWith1MViews AS
(
    SELECT
        channel_name,
        COUNT(video_id) AS viral_videos
    FROM video_statistics
    WHERE view_count > 1000000
    GROUP BY channel_name
)

SELECT
    t.channel_name,
    t.total_videos,
    COALESCE(v.viral_videos, 0) AS viral_videos,
    cast(
        COALESCE(v.viral_videos, 0) * 100.0
        / NULLIF(t.total_videos, 0)
		as decimal(10,2)) AS viral_rate
FROM TotalVideos t
LEFT JOIN VideosWith1MViews v
    ON t.channel_name = v.channel_name;

--high_engagement
create view vw_high_engagement as
with VideoEngagemenRate as(
select 
    video_id,
    channel_name,
    cast(
    ((like_count + comment_count) * 100.0)
    / NULLIF(view_count,0) as decimal(10,2)
) AS engagement_rate
from video_statistics
),
AvgEngagementRate as
(
select 
    cast(AVG(engagement_rate) as decimal(10,2)) as avg_engagement_rate
from VideoEngagemenRate
),
HighEngagement_Vidoes as(
    select 
        channel_name,
        count(video_id) as high_engagement_video
    from VideoEngagemenRate
    where engagement_rate>(select avg_engagement_rate from AvgEngagementRate)
    group by channel_name),
TotalVideos as
(
    select
        channel_name,
        count(video_id) as TotalVideos
    from video_statistics
    group by channel_name
)

SELECT
    t.channel_name,
    t.TotalVideos,
    COALESCE(h.high_engagement_video,0) AS high_engagement_video,
    CAST(
        COALESCE(h.high_engagement_video,0) *100.0
        / NULLIF(t.TotalVideos,0)
        AS DECIMAL(10,2)
    ) AS HighEngagementPercentage
FROM TotalVideos t
LEFT JOIN HighEngagement_Vidoes h
ON t.channel_name = h.channel_name;

--views per subscriber
create view vw_views_per_subscribers as
SELECT
    channel_name,
    cast(
        total_views * 1.0 / NULLIF(subscribers, 0) as decimal(10,2)) AS views_per_subscriber
FROM channel_statistics;

--upload_consistency

create view vw_upload_consistency as
with PreviousUpload as(
select 
    channel_name,
    published_date,
    LAG(published_date,1) over(partition by channel_name order by published_date) as previous_upload
from video_statistics
),
DaysBetweenUploads as(
    select
        *,
        DATEDIFF(day,previous_upload,published_date) as days_between_upload
    from PreviousUpload
)

select 
    channel_name,
    round(avg(days_between_upload),2) as avg_days_between_uploads
from DaysBetweenUploads
group by channel_name;



alter view vw_high_engagement as
with VideoEngagemenRate as(
select 
    video_id,
    channel_name,
    cast(
    ((like_count + comment_count) * 100.0)
    / NULLIF(view_count,0) as decimal(10,2)
) AS engagement_rate
from video_statistics
),
AvgEngagementRate as
(
select 
    cast(AVG(engagement_rate) as decimal(10,2)) as avg_engagement_rate
from VideoEngagemenRate
),
HighEngagement_Vidoes as(
    select 
        channel_name,
        count(video_id) as high_engagement_video
    from VideoEngagemenRate
    where engagement_rate>(select avg_engagement_rate from AvgEngagementRate)
    group by channel_name),
TotalVideos as
(
    select
        channel_name,
        count(video_id) as TotalVideos
    from video_statistics
    group by channel_name
)

SELECT
    t.channel_name,
    t.TotalVideos,
    COALESCE(h.high_engagement_video,0) AS high_engagement_video,
    CAST(
        COALESCE(h.high_engagement_video,0) *100.0
        / NULLIF(t.TotalVideos,0)
        AS DECIMAL(10,2)
    ) AS HighEngagementPercentage
FROM TotalVideos t
LEFT JOIN HighEngagement_Vidoes h
ON t.channel_name = h.channel_name;


CREATE VIEW vw_channel_metrics AS
SELECT
    c.channel_name,
    c.subscribers,
    a.avg_views,
    e.engagemnet_rate,
    vr.viral_rate,
    h.HighEngagementPercentage,
    vp.views_per_subscriber,
    u.avg_days_between_uploads
FROM channel_info c
INNER JOIN vw_avg_views a
    ON c.channel_name = a.channel_name
INNER JOIN vw_engagement_rate e
    ON c.channel_name = e.channel_name
INNER JOIN vw_viral_rate vr
    ON c.channel_name = vr.channel_name
INNER JOIN vw_high_engagement h
    ON c.channel_name = h.channel_name
INNER JOIN vw_views_per_subscribers vp
    ON c.channel_name = vp.channel_name
INNER JOIN vw_upload_consistency u
    ON c.channel_name = u.channel_name;

CREATE VIEW vw_creator_score AS

WITH MinMaxValues AS
(
    SELECT
        MIN(subscribers) AS min_subscribers,
        MAX(subscribers) AS max_subscribers,

        MIN(avg_views) AS min_avg_views,
        MAX(avg_views) AS max_avg_views,

        MIN(engagemnet_rate) AS min_engagement_rate,
        MAX(engagemnet_rate) AS max_engagement_rate,

        MIN(viral_rate) AS min_viral_rate,
        MAX(viral_rate) AS max_viral_rate,

        MIN(HighEngagementPercentage) AS min_high_engagement,
        MAX(HighEngagementPercentage) AS max_high_engagement,

        MIN(views_per_subscriber) AS min_views_per_subscriber,
        MAX(views_per_subscriber) AS max_views_per_subscriber

    FROM vw_channel_metrics
),

NormalizedMetrics AS
(
    SELECT
        m.channel_name,

        m.subscribers,
        m.avg_views,
        m.engagemnet_rate,
        m.viral_rate,
        m.HighEngagementPercentage,
        m.views_per_subscriber,

        -----------------------------------------
        -- Normalize Subscribers
        -----------------------------------------
        CAST(
            (m.subscribers-mm.min_subscribers)*1.0/
            NULLIF(mm.max_subscribers-mm.min_subscribers,0)
            AS DECIMAL(10,4)
        ) AS norm_subscribers,

        -----------------------------------------
        -- Normalize Avg Views
        -----------------------------------------
        CAST(
            (m.avg_views-mm.min_avg_views)*1.0/
            NULLIF(mm.max_avg_views-mm.min_avg_views,0)
            AS DECIMAL(10,4)
        ) AS norm_avg_views,

        -----------------------------------------
        -- Normalize Engagement Rate
        -----------------------------------------
        CAST(
            (m.engagemnet_rate-mm.min_engagement_rate)*1.0/
            NULLIF(mm.max_engagement_rate-mm.min_engagement_rate,0)
            AS DECIMAL(10,4)
        ) AS norm_engagement,

        -----------------------------------------
        -- Normalize Viral Rate
        -----------------------------------------
        CAST(
            (m.viral_rate-mm.min_viral_rate)*1.0/
            NULLIF(mm.max_viral_rate-mm.min_viral_rate,0)
            AS DECIMAL(10,4)
        ) AS norm_viral,

        -----------------------------------------
        -- Normalize High Engagement %
        -----------------------------------------
        CAST(
            (m.HighEngagementPercentage-mm.min_high_engagement)*1.0/
            NULLIF(mm.max_high_engagement-mm.min_high_engagement,0)
            AS DECIMAL(10,4)
        ) AS norm_high_engagement,

        -----------------------------------------
        -- Normalize Views per Subscriber
        -----------------------------------------
        CAST(
            (m.views_per_subscriber-mm.min_views_per_subscriber)*1.0/
            NULLIF(mm.max_views_per_subscriber-mm.min_views_per_subscriber,0)
            AS DECIMAL(10,4)
        ) AS norm_views_per_subscriber

    FROM vw_channel_metrics m
    CROSS JOIN MinMaxValues mm
),

CreatorScore AS
(
    SELECT
        *,

        ROUND(

            norm_subscribers * 0.30 +

            norm_avg_views * 0.25 +

            norm_engagement * 0.20 +

            norm_viral * 0.10 +

            norm_high_engagement * 0.10 +

            norm_views_per_subscriber * 0.05

        ,4) AS creator_score

    FROM NormalizedMetrics
)

SELECT

    DENSE_RANK() OVER
    (
        ORDER BY creator_score DESC
    ) AS creator_rank,

    channel_name,

    subscribers,

    avg_views,

    engagemnet_rate as engagement_rate,

    viral_rate,

    HighEngagementPercentage,

    views_per_subscriber,

    creator_score

FROM CreatorScore;

select *
from vw_creator_score
order by creator_rank;

CREATE OR ALTER VIEW vw_creator_score
AS

WITH MinMaxValues AS
(
    SELECT
        MIN(subscribers) AS min_subscribers,
        MAX(subscribers) AS max_subscribers,

        MIN(avg_views) AS min_avg_views,
        MAX(avg_views) AS max_avg_views,

        MIN(engagemnet_rate) AS min_engagement_rate,
        MAX(engagemnet_rate) AS max_engagement_rate,

        MIN(viral_rate) AS min_viral_rate,
        MAX(viral_rate) AS max_viral_rate,

        MIN(HighEngagementPercentage) AS min_high_engagement,
        MAX(HighEngagementPercentage) AS max_high_engagement,

        MIN(views_per_subscriber) AS min_views_per_subscriber,
        MAX(views_per_subscriber) AS max_views_per_subscriber

    FROM vw_channel_metrics
),

NormalizedMetrics AS
(
    SELECT

        m.channel_name,
        m.country_name,

        m.subscribers,
        m.total_views,
        m.total_videos,

        m.avg_views,
        m.engagemnet_rate,
        m.viral_rate,
        m.HighEngagementPercentage,
        m.views_per_subscriber,
        m.avg_days_between_uploads,

        -----------------------------------
        -- Normalized Subscribers
        -----------------------------------
        CAST(
            (m.subscribers - mm.min_subscribers) * 1.0
            / NULLIF(mm.max_subscribers - mm.min_subscribers,0)
            AS DECIMAL(10,4)
        ) AS norm_subscribers,

        -----------------------------------
        -- Normalized Average Views
        -----------------------------------
        CAST(
            (m.avg_views - mm.min_avg_views) * 1.0
            / NULLIF(mm.max_avg_views - mm.min_avg_views,0)
            AS DECIMAL(10,4)
        ) AS norm_avg_views,

        -----------------------------------
        -- Normalized Engagement Rate
        -----------------------------------
        CAST(
            (m.engagemnet_rate - mm.min_engagement_rate) * 1.0
            / NULLIF(mm.max_engagement_rate - mm.min_engagement_rate,0)
            AS DECIMAL(10,4)
        ) AS norm_engagement,

        -----------------------------------
        -- Normalized Viral Rate
        -----------------------------------
        CAST(
            (m.viral_rate - mm.min_viral_rate) * 1.0
            / NULLIF(mm.max_viral_rate - mm.min_viral_rate,0)
            AS DECIMAL(10,4)
        ) AS norm_viral,

        -----------------------------------
        -- Normalized High Engagement %
        -----------------------------------
        CAST(
            (m.HighEngagementPercentage - mm.min_high_engagement) * 1.0
            / NULLIF(mm.max_high_engagement - mm.min_high_engagement,0)
            AS DECIMAL(10,4)
        ) AS norm_high_engagement,

        -----------------------------------
        -- Normalized Views per Subscriber
        -----------------------------------
        CAST(
            (m.views_per_subscriber - mm.min_views_per_subscriber) * 1.0
            / NULLIF(mm.max_views_per_subscriber - mm.min_views_per_subscriber,0)
            AS DECIMAL(10,4)
        ) AS norm_views_per_subscriber

    FROM vw_channel_metrics m
    CROSS JOIN MinMaxValues mm
),

CreatorScore AS
(
    SELECT
        *,

        ROUND(

            (norm_subscribers * 0.30) +

            (norm_avg_views * 0.25) +

            (norm_engagement * 0.20) +

            (norm_viral * 0.10) +

            (norm_high_engagement * 0.10) +

            (norm_views_per_subscriber * 0.05)

        ,4) AS creator_score

    FROM NormalizedMetrics
)

SELECT

    DENSE_RANK() OVER
    (
        ORDER BY creator_score DESC
    ) AS creator_rank,

    channel_name,

    country_name,

    subscribers,

    total_views,

    total_videos,

    avg_views,

    engagemnet_rate AS engagement_rate,

    viral_rate,

    HighEngagementPercentage AS high_engagement_percentage,

    views_per_subscriber,

    avg_days_between_uploads,

    creator_score

FROM CreatorScore;

CREATE or Alter VIEW vw_channel_metrics AS
SELECT
    c.channel_name,
    c.country_name,
    c.subscribers,
    c.total_views,
    c.total_videos,
    a.avg_views,
    e.engagemnet_rate,
    vr.viral_rate,
    h.HighEngagementPercentage,
    vp.views_per_subscriber,
    u.avg_days_between_uploads
FROM channel_info c
INNER JOIN vw_avg_views a
    ON c.channel_name = a.channel_name
INNER JOIN vw_engagement_rate e
    ON c.channel_name = e.channel_name
INNER JOIN vw_viral_rate vr
    ON c.channel_name = vr.channel_name
INNER JOIN vw_high_engagement h
    ON c.channel_name = h.channel_name
INNER JOIN vw_views_per_subscribers vp
    ON c.channel_name = vp.channel_name
INNER JOIN vw_upload_consistency u
    ON c.channel_name = u.channel_name;

CREATE OR ALTER VIEW vw_dashboard_kpis
AS

SELECT

    COUNT(*) AS total_channels,

    SUM(subscribers) AS total_subscribers,

    SUM(total_views) AS total_views,

    SUM(total_videos) AS total_videos,

    ROUND(AVG(avg_views),2) AS avg_views_per_video,

    ROUND(AVG(engagement_rate),2) AS avg_engagement_rate,

    ROUND(AVG(viral_rate),2) AS avg_viral_rate,

    ROUND(AVG(creator_score),4) AS avg_creator_score

FROM vw_creator_score;

select *
from vw_dashboard_kpis;

CREATE OR ALTER VIEW vw_country_summary
AS

SELECT

    country_name,

    COUNT(*) AS total_channels,

    SUM(subscribers) AS total_subscribers,

    SUM(total_views) AS total_views,

    AVG(creator_score) AS avg_creator_score,

    AVG(engagement_rate) AS avg_engagement_rate

FROM vw_creator_score

GROUP BY country_name;

select *
from vw_country_summary;

CREATE OR ALTER VIEW vw_top_creators
AS

SELECT TOP (10)
*

FROM vw_creator_score

ORDER BY creator_score DESC;

select *
from vw_top_creators;