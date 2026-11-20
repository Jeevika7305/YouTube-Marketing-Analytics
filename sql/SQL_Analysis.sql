--Phase-1 Data Validation

select 
	channel_id,
	count(*) as channel_count
from channel_statistics
group by channel_id
having count(*)>1;

select 
	video_id,
	count(*) as channel_count
from video_statistics
group by video_id
having count(*)>1;

select count(*) as orphan_videos
from video_statistics v
left join channel_statistics c
on c.channel_id=v.channel_id
where c.channel_id is null;

select *
from channel_statistics
where subscribers is null or total_videos is null;

select 
	sum(case when channel_id is null then 1 else 0 end) as missing_channel_id
from channel_statistics;

select 
	sum(case when video_id is null then 1 else 0 end) as missing_video_id
from video_statistics;

select 
	channel_name 
from channel_statistics
where country_name='Unknown';

select channel_name
from channel_statistics
where published_at is null;

select channel_name
from channel_statistics
where subscribers=0 or total_views=0 or total_videos=0;

select video_id
from video_statistics
where view_count<0 or like_count<0 or duration_seconds<0;

SELECT
    channel_name,
	channel_id,
    subscribers,
    total_videos,
    total_views
FROM channel_statistics
WHERE total_videos = 0;

select 
	v.channel_id,
	v.channel_name,
	c.channel_id,
	c.channel_name
from video_statistics v
left join channel_statistics c
on v.channel_id=c.channel_id;

select 
	video_id,
	like_count,
	view_count
from video_statistics
where like_count>view_count;

select 
	video_id,
	like_count,
	comment_count
from video_statistics
where comment_count>view_count;

select 
	channel_id,
	count(custom_url)
from channel_statistics
group by channel_id
having count(custom_url)>1;

select 
	channel_name,
	channel_id,
	count(*) as channel_count
from channel_statistics
group by channel_name,channel_id;

select 
	channel_id
from channel_statistics
where published_at>GETDATE();

select 
	video_id
from video_statistics
where published_date>GETDATE();

select c.channel_name
from channel_statistics c
left join video_statistics v
on c.channel_id=v.channel_id
where c.published_at>v.published_date;

select 
	top 1 with ties
	channel_name,
	subscribers
from channel_statistics
order by subscribers desc;

select 
	top 1 with ties
	channel_name,
	total_views
from channel_statistics
order by total_views desc;

select 
	top 1 with ties
	channel_name,
	total_videos
from channel_statistics
order by total_videos desc;

select 
	top 1 with ties
	video_id,
	view_count
from video_statistics
order by view_count desc;

select 
	top 1 with ties
	video_id,
	like_count
from video_statistics
order by like_count desc;

select 
	top 1 with ties
	video_id,
	comment_count
from video_statistics
order by comment_count desc;

select 
	top 1 with ties
	video_id,
	duration_seconds
from video_statistics
order by duration_seconds desc;

select 
	top 1 with ties
	video_id,
	duration_seconds
from video_statistics
where duration_seconds!=0
order by duration_seconds;

--understand the dataset(Phase 2)
select count(*) as total_channels
from channel_statistics;

select count(*) as total_videos
from video_statistics;


--country contibution

select 
	country_name,
	count(*) as channel_count
from channel_statistics
group by country_name
order by channel_count desc;

--largest channels by subscribers

select 
	top 20
	channel_name,
	subscribers
from channel_statistics
order by subscribers desc;

--largest channels by total_views

select 
	top 20
	channel_name,
	total_views
from channel_statistics
order by total_views desc;

--oldest channels

select top 20
	channel_id,
	format(cast(published_at as date),'dd-MM-yyyy') as published_date
from channel_statistics
order by published_at;

--Phase3 Video Analysis

--high performing videos
select 
	top 20
	video_id,
	channel_name,
	view_count
from video_statistics
order by view_count desc;

--most liked videos
select 
	top 20
	video_id,
	channel_name,
	like_count
from video_statistics
order by like_count desc;

--most commented videos
select 
	top 20
	video_id,
	channel_name,
	comment_count
from video_statistics
order by comment_count desc;

--avg video duration

select 
	avg(duration_seconds) as avg_video_duartion
from video_statistics;

--channels with most videos

select 
	top 20
	channel_name,
	count(video_id) as video_count
from video_statistics
group by channel_name
order by count(video_id) desc;



--EDA

--How many unique channels are represented in the video dataset?
select 
	count(distinct channel_name) as channels
from video_statistics;

--How many countries are represented in the channel dataset?

select 
	count(distinct country_name) as Country_Count
from channel_statistics;

--What is the total number of subscribers across all channels?

select 
	sum(subscribers) as total_subscribers
from channel_statistics;

--What is the total number of views across all channels?

select 
	sum(total_views) as total_views
from channel_statistics;

--What is the total number of videos uploaded by all channels?

select
	sum(total_videos) as total_videos
from channel_statistics;

--What is the average subscriber count per channel?

select
	AVG(subscribers) as avgSubscribers
from channel_statistics;

--What is the average number of uploaded videos per channel?

select
	avg(total_videos) as avgVideos
from channel_statistics;


--What is the average view count per video?
select
	avg(view_count) as avgVideos
from video_statistics;

--Section B: Channel Analysis

--List the Top 10 channels by subscriber count
select 
	top 10
	channel_name,
	subscribers
from channel_statistics
order by subscribers desc;

--List the Top 10 channels by total views.

select 
	top 10
	channel_name,
	total_views
from channel_statistics
order by total_views desc;

--List the Top 10 channels by total uploaded videos

select 
	top 10
	channel_name,
	total_videos
from channel_statistics
order by total_videos desc;

--Find the Top 10 newest channels.

select 
	top 10
	channel_name,
	cast(published_at as date) as published_date
from channel_statistics
order by published_at desc;

--Find the Top 10 oldest channels.

select 
	top 10
	channel_name,
	cast(published_at as date) as published_date
from channel_statistics
order by published_at;

--Which channels have more than 100 million subscribers?

select 
	channel_name,
	subscribers
from channel_statistics
where subscribers>10000000
order by subscribers desc;

--Which channels have uploaded more than 10,000 videos?

select 
	channel_name,
	total_videos
from channel_statistics
where total_videos>10000
order by total_videos desc;

--Which channels have more than 1 billion total views?

select 
	channel_name,
	total_views
from channel_statistics
where total_views>100000000
order by total_views desc;

--Country Analysis

--how many channels belongs to each country?

select 
	country_name,
	count(channel_id) as channel_count
from channel_statistics
group by country_name;

--which country has the highest number of subscribers?

select 
	top 1 with ties
	country_name,
	sum(subscribers) as totalsubscribers
from channel_statistics
group by country_name
order by totalsubscribers desc;

--Which countries have the highest total channel views?

select 
	top 1 with ties
	country_name,
	sum(total_views) as totalViews
from channel_statistics
group by country_name
order by totalViews desc;

--Which countries have the highest average subscriber count?

select 
	top 1 with ties
	country_name,
	avg(subscribers) as avgsubscribers
from channel_statistics
group by country_name
order by avgsubscribers desc;

--Which countries have the highest average total views?

select 
	top 1 with ties
	country_name,
	avg(total_views) as avgtotalViews
from channel_statistics
group by country_name
order by avgtotalViews desc;

--Which countries have the highest average uploaded videos?

select 
	top 1 with ties
	country_name,
	avg(total_videos) as avgtotalVideos
from channel_statistics
group by country_name
order by avgtotalVideos desc;

--Which countries have only one channel in the dataset?

select 
	country_name,
	COUNT(channel_id) as channels
from channel_statistics
group by country_name
having COUNT(channel_id)=1;

--How many channels have no country information?

select 
	count(channel_id) as channels_with_no_countryInfo
from channel_statistics
where country_name='Unknown';

--Video Analysis

--List the Top 20 most viewed videos.
select 
	top 20
	video_id,
	video_title,
	view_count
from video_statistics
order by view_count desc

--List the Top 20 most liked videos.
select 
	top 20
	video_id,
	video_title,
	like_count
from video_statistics
order by like_count desc;

--List the Top 20 most commented videos.
select 
	top 20
	video_id,
	video_title,
	comment_count
from video_statistics
order by comment_count desc;

--Find the average video duration.
select 
	AVG(duration_seconds) as AvgVideoDuration
from video_statistics;

--Find the longest 20 videos.
select 
	top 20
	video_id,
	duration_seconds
from video_statistics
order by duration_seconds desc;

--Find the shortest 20 videos.
select 
	top 20
	video_id,
	duration_seconds
from video_statistics
where duration_seconds!=0
order by duration_seconds;

--Which videos have more than 100 million views?
select 
	video_id,
	video_title,
	view_count
from video_statistics
where view_count>100000000;

--Which videos have more than 10 million likes?
select 
	video_id,
	video_title,
	like_count
from video_statistics
where like_count>1000000;

--Which videos have more than 1 million comments?
select 
	video_id,
	video_title,
	comment_count
from video_statistics
where comment_count>100000;

--category analysis

--How many videos belong to each category?
select 
	vc.category_name,
	count(video_id) as videoCount
from video_statistics vs
left join video_categories vc
on vs.category_id=vc.category_id
group by vc.category_name
order by videoCount desc;

--Which category has the highest average views?
select 
	top 1
	vc.category_name,
	avg(view_count) as avgviews
from video_statistics vs 
left join video_categories vc
on vs.category_id=vc.category_id
group by vc.category_name
order by avgviews desc;

--Which category has the highest average likes?
select 
	top 1
	vc.category_name,
	avg(like_count) as avglikes
from video_statistics vs 
left join video_categories vc
on vs.category_id=vc.category_id
group by vc.category_name
order by avglikes desc;

--Which category has the highest average comments?
select 
	top 1
	vc.category_name,
	avg(comment_count) as avgcomments
from video_statistics vs 
left join video_categories vc
on vs.category_id=vc.category_id
group by vc.category_name
order by avgcomments desc;

--Which category has the longest average duration?
select 
	top 1
	vc.category_name,
	avg(duration_seconds) as avgDuration
from video_statistics vs 
left join video_categories vc
on vs.category_id=vc.category_id
group by vc.category_name
order by avgDuration desc;


--Upload Trends
--How many channels were created each year?
select 
	YEAR(published_at) as Year,
	count(channel_id) as channel_count
from channel_statistics
group by YEAR(published_at)
order by Year;

--How many videos were published each year?
select 
	YEAR(published_date) as year,
	count(video_id) as video_count
from video_statistics
group by YEAR(published_date)
order by year;

--How many videos were published each month?
select 
	month(published_date) as month,
	count(video_id) as video_count
from video_statistics
group by month(published_date)
order by month;

--Which year had the highest number of channel creations?
select 
	top 1
	YEAR(published_at) as Year,
	count(channel_id) as channel_count
from channel_statistics
group by YEAR(published_at)
order by channel_count desc;

--Which year had the highest number of published videos?
select 
	top 1
	YEAR(published_date) as year,
	count(video_id) as video_count
from video_statistics
group by YEAR(published_date)
order by video_count desc;


select 
	channel_name,
	subscribers,
	total_views
from channel_statistics
where total_views>0;

select 
	channel_name,
	total_videos,
	subscribers
from channel_statistics
where total_views>0;

select 
	video_id,
	duration_seconds,
	view_count
from video_statistics;


select 
	video_id,
	duration_seconds,
	comment_count
from video_statistics;

select 
	video_id,
	like_count,
	comment_count
from video_statistics;

select 
	channel_name
from channel_statistics
where subscribers>(select avg(subscribers) from channel_statistics);

select 
	channel_name
from channel_statistics
where total_views<(select avg(total_views) from channel_statistics);

select top 20 *
from video_statistics;