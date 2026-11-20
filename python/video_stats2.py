import os
import time
import re
import pandas as pd

from dotenv import load_dotenv
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError


# ==========================================================
# CONFIGURATION
# ==========================================================

MAX_TOTAL_VIDEOS = 27000
VIDEOS_PER_CHANNEL = 30

INPUT_FILE = "data/raw/channel_statistics.csv"
OUTPUT_FILE = "data/video_statistics_new.csv"


# ==========================================================
# LOAD API KEY
# ==========================================================

load_dotenv()

API_KEY = os.getenv("YOUTUBE_API_KEY")

if not API_KEY:
    raise ValueError("YOUTUBE_API_KEY not found in .env file.")

youtube = build(
    "youtube",
    "v3",
    developerKey=API_KEY
)


# ==========================================================
# LOAD CHANNEL DATA
# ==========================================================

channels_df = pd.read_csv(
    INPUT_FILE,
    encoding="cp1252"
)

playlist_ids = (
    channels_df["uploads_playlist"]
    .dropna()
    .drop_duplicates()
    .tolist()
)

total_channels = len(playlist_ids)


print("=" * 60)
print(f"Total Playlists Found : {total_channels}")
print(f"Videos Per Channel    : {VIDEOS_PER_CHANNEL}")
print(f"Maximum Total Videos  : {MAX_TOTAL_VIDEOS}")
print("=" * 60)


# ==========================================================
# CONVERT YOUTUBE DURATION TO SECONDS
# ==========================================================

def convert_duration_to_seconds(duration):
    """
    Converts YouTube ISO 8601 duration into seconds.

    Examples:
        PT45S       -> 45
        PT4M32S     -> 272
        PT1H10M25S  -> 4225

    Returns None if duration is missing or invalid.
    """

    if not duration:
        return None

    duration_pattern = re.compile(
        r"PT"
        r"(?:(\d+)H)?"
        r"(?:(\d+)M)?"
        r"(?:(\d+)S)?"
    )

    match = duration_pattern.fullmatch(duration)

    if not match:
        return None

    hours = int(match.group(1) or 0)
    minutes = int(match.group(2) or 0)
    seconds = int(match.group(3) or 0)

    total_seconds = (
        hours * 3600
        + minutes * 60
        + seconds
    )

    return total_seconds


# ==========================================================
# GET VIDEO IDS FROM UPLOADS PLAYLIST
# ==========================================================

def get_video_ids(upload_playlist_id, max_videos=10):

    video_ids = []
    next_page_token = None

    while len(video_ids) < max_videos:

        try:

            request = youtube.playlistItems().list(
                part="contentDetails",
                playlistId=upload_playlist_id,
                maxResults=min(
                    50,
                    max_videos - len(video_ids)
                ),
                pageToken=next_page_token
            )

            response = request.execute()

        except HttpError as e:

            if e.resp.status == 404:

                print(
                    f"Invalid Playlist : {upload_playlist_id}"
                )

                return []

            if e.resp.status == 403:

                print("\nYouTube API quota exceeded.")
                raise

            print(
                f"API Error for playlist "
                f"{upload_playlist_id}: {e}"
            )

            return []

        for item in response.get("items", []):

            video_id = item.get(
                "contentDetails",
                {}
            ).get("videoId")

            if video_id:
                video_ids.append(video_id)

        next_page_token = response.get(
            "nextPageToken"
        )

        if not next_page_token:
            break

    return video_ids


# ==========================================================
# GET VIDEO STATISTICS
# ==========================================================

def get_video_statistics(video_ids):

    video_stats = []

    # YouTube allows a maximum of 50 video IDs per request
    for i in range(0, len(video_ids), 50):

        batch = video_ids[i:i + 50]

        try:

            request = youtube.videos().list(
                part="snippet,statistics,contentDetails",
                id=",".join(batch)
            )

            response = request.execute()

        except HttpError as e:

            print(
                f"Error retrieving video statistics: {e}"
            )

            continue

        for video in response.get("items", []):

            snippet = video.get(
                "snippet",
                {}
            )

            statistics = video.get(
                "statistics",
                {}
            )

            content = video.get(
                "contentDetails",
                {}
            )

            # --------------------------------------------------
            # Raw duration returned by YouTube
            # --------------------------------------------------

            youtube_duration = content.get(
                "duration"
            )

            duration_seconds = (
                convert_duration_to_seconds(
                    youtube_duration
                )
            )

            # --------------------------------------------------
            # Statistics
            #
            # IMPORTANT:
            # Missing API values become None, NOT 0.
            # --------------------------------------------------

            view_count = (
                int(statistics["viewCount"])
                if "viewCount" in statistics
                else None
            )

            like_count = (
                int(statistics["likeCount"])
                if "likeCount" in statistics
                else None
            )

            comment_count = (
                int(statistics["commentCount"])
                if "commentCount" in statistics
                else None
            )

            favorite_count = (
                int(statistics["favoriteCount"])
                if "favoriteCount" in statistics
                else None
            )

            video_stats.append({

                "video_id": video.get(
                    "id"
                ),

                "channel_id": snippet.get(
                    "channelId"
                ),

                "channel_title": snippet.get(
                    "channelTitle"
                ),

                "title": snippet.get(
                    "title"
                ),

                "published_at": snippet.get(
                    "publishedAt"
                ),

                "description": snippet.get(
                    "description"
                ),

                "category_id": snippet.get(
                    "categoryId"
                ),

                "duration": youtube_duration,

                "duration_seconds": duration_seconds,

                "view_count": view_count,

                "like_count": like_count,

                "comment_count": comment_count,

                "favorite_count": favorite_count
            })

    return video_stats


# ==========================================================
# MAIN COLLECTION LOOP
# ==========================================================

all_video_statistics = []

processed_channels = 0
successful_channels = 0

for playlist in playlist_ids:

    # Stop once total video limit is reached
    if len(all_video_statistics) >= MAX_TOTAL_VIDEOS:
        break

    processed_channels += 1

    print("\n" + "-" * 60)

    print(
        f"Processing Channel "
        f"{processed_channels}/{total_channels}"
    )

    # ------------------------------------------------------
    # Get latest video IDs
    # ------------------------------------------------------

    video_ids = get_video_ids(
        playlist,
        max_videos=VIDEOS_PER_CHANNEL
    )

    if not video_ids:

        print("No videos found.")

        continue

    # ------------------------------------------------------
    # Get video statistics
    # ------------------------------------------------------

    stats = get_video_statistics(
        video_ids
    )

    if not stats:

        print("No statistics retrieved.")

        continue

    successful_channels += 1

    # ------------------------------------------------------
    # Respect MAX_TOTAL_VIDEOS
    # ------------------------------------------------------

    remaining = (
        MAX_TOTAL_VIDEOS
        - len(all_video_statistics)
    )

    all_video_statistics.extend(
        stats[:remaining]
    )

    print(
        f"Videos from Channel    : {len(stats)}"
    )

    print(
        f"Total Videos Collected  : "
        f"{len(all_video_statistics)}"
    )

    print(
        f"Successful Channels     : "
        f"{successful_channels}"
    )

    # Small delay between requests
    time.sleep(0.1)


# ==========================================================
# CREATE DATAFRAME
# ==========================================================

video_df = pd.DataFrame(
    all_video_statistics
)


# ==========================================================
# REMOVE DUPLICATE VIDEOS
# ==========================================================

if not video_df.empty:

    before_duplicates = len(video_df)

    video_df.drop_duplicates(
        subset="video_id",
        inplace=True
    )

    duplicates_removed = (
        before_duplicates - len(video_df)
    )

    video_df.reset_index(
        drop=True,
        inplace=True
    )

else:

    duplicates_removed = 0


# ==========================================================
# DATA QUALITY FLAGS
# ==========================================================

if not video_df.empty:

    video_df["data_quality_flag"] = "Valid"

    # ------------------------------------------------------
    # Missing view count
    # ------------------------------------------------------

    missing_views = (
        video_df["view_count"].isna()
    )

    video_df.loc[
        missing_views,
        "data_quality_flag"
    ] = "Missing View Count"

    # ------------------------------------------------------
    # Missing duration
    # ------------------------------------------------------

    missing_duration = (
        video_df["duration_seconds"].isna()
    )

    video_df.loc[
        missing_duration,
        "data_quality_flag"
    ] = "Missing Duration"

    # ------------------------------------------------------
    # Likes/comments with zero views
    #
    # This is suspicious because engagement exists
    # while the recorded view count is zero.
    # ------------------------------------------------------

    engagement_without_views = (
        (video_df["view_count"] == 0)
        &
        (
            (video_df["like_count"].fillna(0) > 0)
            |
            (video_df["comment_count"].fillna(0) > 0)
        )
    )

    video_df.loc[
        engagement_without_views,
        "data_quality_flag"
    ] = "Invalid: Engagement Without Views"

    # ------------------------------------------------------
    # Likes greater than views
    # ------------------------------------------------------

    likes_greater_than_views = (
        video_df["view_count"].notna()
        &
        video_df["like_count"].notna()
        &
        (video_df["view_count"] > 0)
        &
        (
            video_df["like_count"]
            > video_df["view_count"]
        )
    )

    video_df.loc[
        likes_greater_than_views,
        "data_quality_flag"
    ] = "Invalid: Likes Greater Than Views"

    # ------------------------------------------------------
    # Comments greater than views
    # ------------------------------------------------------

    comments_greater_than_views = (
        video_df["view_count"].notna()
        &
        video_df["comment_count"].notna()
        &
        (video_df["view_count"] > 0)
        &
        (
            video_df["comment_count"]
            > video_df["view_count"]
        )
    )

    video_df.loc[
        comments_greater_than_views,
        "data_quality_flag"
    ] = "Invalid: Comments Greater Than Views"


# ==========================================================
# SAVE CSV
# ==========================================================

video_df.to_csv(
    OUTPUT_FILE,
    index=False
)


# ==========================================================
# DATA QUALITY SUMMARY
# ==========================================================

if not video_df.empty:

    missing_view_count = video_df[
        "view_count"
    ].isna().sum()

    missing_like_count = video_df[
        "like_count"
    ].isna().sum()

    missing_comment_count = video_df[
        "comment_count"
    ].isna().sum()

    missing_duration_count = video_df[
        "duration_seconds"
    ].isna().sum()

    engagement_without_views_count = (
        (
            (video_df["view_count"] == 0)
            &
            (
                (video_df["like_count"].fillna(0) > 0)
                |
                (video_df["comment_count"].fillna(0) > 0)
            )
        )
        .sum()
    )

else:

    missing_view_count = 0
    missing_like_count = 0
    missing_comment_count = 0
    missing_duration_count = 0
    engagement_without_views_count = 0


# ==========================================================
# FINAL SUMMARY
# ==========================================================

coverage_percentage = (
    successful_channels / total_channels * 100
    if total_channels > 0
    else 0
)


print("\n" + "=" * 60)
print("VIDEO COLLECTION COMPLETED")
print("=" * 60)

print(
    f"Total Channels Found       : "
    f"{total_channels}"
)

print(
    f"Channels Processed         : "
    f"{processed_channels}"
)

print(
    f"Channels With Videos       : "
    f"{successful_channels}"
)

print(
    f"Channel Coverage           : "
    f"{coverage_percentage:.2f}%"
)

print(
    f"Total Videos Collected     : "
    f"{len(video_df)}"
)

print(
    f"Videos Per Channel         : "
    f"{VIDEOS_PER_CHANNEL}"
)

print(
    f"Duplicate Videos Removed   : "
    f"{duplicates_removed}"
)

print(
    f"Missing View Counts        : "
    f"{missing_view_count}"
)

print(
    f"Missing Like Counts        : "
    f"{missing_like_count}"
)

print(
    f"Missing Comment Counts     : "
    f"{missing_comment_count}"
)

print(
    f"Missing Durations          : "
    f"{missing_duration_count}"
)

print(
    f"Engagement Without Views   : "
    f"{engagement_without_views_count}"
)

print(
    f"Output File                : "
    f"{OUTPUT_FILE}"
)

print("=" * 60)


# ==========================================================
# SHOW FIRST 5 RECORDS
# ==========================================================

print("\nFirst 5 Records:")

print(
    video_df.head()
)