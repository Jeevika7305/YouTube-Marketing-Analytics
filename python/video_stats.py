import os
import time
import pandas as pd

from dotenv import load_dotenv
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError


# ==========================================================
# CONFIGURATION
# ==========================================================

MAX_TOTAL_VIDEOS = 10000       # Maximum total videos to collect
VIDEOS_PER_CHANNEL = 10        # Latest videos per channel

INPUT_FILE = "data/raw/channel_statistics.csv"
OUTPUT_FILE = "data/video_statistics.csv"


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
channels_df = pd.read_csv(INPUT_FILE, encoding="cp1252")

playlist_ids = (
    channels_df["uploads_playlist"]
    .dropna()
    .drop_duplicates()
    .tolist()
)

total_channels = len(playlist_ids)

print("=" * 60)
print(f"Total Playlists Found : {total_channels}")
print(f"Videos Per Channel   : {VIDEOS_PER_CHANNEL}")
print(f"Maximum Total Videos : {MAX_TOTAL_VIDEOS}")
print("=" * 60)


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

            # Invalid / deleted / private playlist
            if e.resp.status == 404:
                print(
                    f"❌ Invalid Playlist : {upload_playlist_id}"
                )
                return []

            # API quota exceeded
            if e.resp.status == 403:
                print("\n❌ YouTube API quota exceeded.")
                raise

            print(f"❌ API Error: {e}")
            return []

        for item in response.get("items", []):

            video_id = item["contentDetails"].get("videoId")

            if video_id:
                video_ids.append(video_id)

        next_page_token = response.get("nextPageToken")

        if not next_page_token:
            break

    return video_ids


# ==========================================================
# GET VIDEO STATISTICS
# ==========================================================

def get_video_statistics(video_ids):

    video_stats = []

    # YouTube API allows maximum 50 IDs per request
    for i in range(0, len(video_ids), 50):

        batch = video_ids[i:i + 50]

        try:

            request = youtube.videos().list(
                part="snippet,statistics,contentDetails",
                id=",".join(batch)
            )

            response = request.execute()

        except HttpError as e:

            print(f"❌ Error retrieving video statistics: {e}")
            continue

        for video in response.get("items", []):

            snippet = video.get("snippet", {})
            statistics = video.get("statistics", {})
            content = video.get("contentDetails", {})

            video_stats.append({

                "video_id": video.get("id"),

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

                "duration": content.get(
                    "duration"
                ),

                "view_count": int(
                    statistics.get(
                        "viewCount",
                        0
                    )
                ),

                "like_count": int(
                    statistics.get(
                        "likeCount",
                        0
                    )
                ),

                "comment_count": int(
                    statistics.get(
                        "commentCount",
                        0
                    )
                ),

                "favorite_count": int(
                    statistics.get(
                        "favoriteCount",
                        0
                    )
                )
            })

    return video_stats


# ==========================================================
# MAIN COLLECTION LOOP
# ==========================================================

all_video_statistics = []

processed_channels = 0
successful_channels = 0

for playlist in playlist_ids:

    # Stop once we reach the total video limit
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

        print("⚠️ No videos found.")

        continue

    # ------------------------------------------------------
    # Get statistics for videos
    # ------------------------------------------------------

    stats = get_video_statistics(video_ids)

    if not stats:

        print("⚠️ No statistics retrieved.")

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
        f"Videos from Channel : {len(stats)}"
    )

    print(
        f"Total Videos Collected : "
        f"{len(all_video_statistics)}"
    )

    print(
        f"Successful Channels : "
        f"{successful_channels}"
    )

    # Small delay between API requests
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

    video_df.drop_duplicates(
        subset="video_id",
        inplace=True
    )

    video_df.reset_index(
        drop=True,
        inplace=True
    )


# ==========================================================
# SAVE CSV
# ==========================================================

video_df.to_csv(
    OUTPUT_FILE,
    index=False
)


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
    f"Total Channels Found     : {total_channels}"
)

print(
    f"Channels Processed       : {processed_channels}"
)

print(
    f"Channels With Videos     : {successful_channels}"
)

print(
    f"Channel Coverage         : "
    f"{coverage_percentage:.2f}%"
)

print(
    f"Total Videos Collected   : "
    f"{len(video_df)}"
)

print(
    f"Videos Per Channel       : "
    f"{VIDEOS_PER_CHANNEL}"
)

print(
    f"Output File              : "
    f"{OUTPUT_FILE}"
)

print("=" * 60)

print("\nFirst 5 Records:")
print(video_df.head())