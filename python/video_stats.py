import os
import time
import pandas as pd

from dotenv import load_dotenv
from googleapiclient.discovery import build
from googleapiclient.errors import HttpError

# ==========================================================
# CONFIGURATION
# ==========================================================

MAX_TOTAL_VIDEOS = 10000          # Stop after collecting 10,000 videos
VIDEOS_PER_CHANNEL = 50           # Latest videos per channel

INPUT_FILE = "data/channel_statistics.csv"
OUTPUT_FILE = "data/video_statistics.csv"

# ==========================================================
# LOAD API KEY
# ==========================================================

load_dotenv()

API_KEY = os.getenv("YOUTUBE_API_KEY")

youtube = build(
    "youtube",
    "v3",
    developerKey=API_KEY
)

# ==========================================================
# LOAD CHANNEL DATA
# ==========================================================

channels_df = pd.read_csv(INPUT_FILE)

playlist_ids = (
    channels_df["uploads_playlist"]
    .dropna()
    .drop_duplicates()
    .tolist()
)

print("=" * 60)
print(f"Total Playlists Found : {len(playlist_ids)}")
print("=" * 60)

# ==========================================================
# GET VIDEO IDS FROM PLAYLIST
# ==========================================================

def get_video_ids(upload_playlist_id, max_videos=50):

    video_ids = []

    next_page_token = None

    while len(video_ids) < max_videos:

        try:

            request = youtube.playlistItems().list(
                part="contentDetails",
                playlistId=upload_playlist_id,
                maxResults=min(50, max_videos - len(video_ids)),
                pageToken=next_page_token
            )

            response = request.execute()

        except HttpError as e:

            # Skip deleted/private playlists
            if e.resp.status == 404:
                print(f"❌ Invalid Playlist : {upload_playlist_id}")
                return []

            # Quota exceeded
            if e.resp.status == 403:
                print("\nYouTube API quota exceeded.")
                raise

            print(e)
            return []

        for item in response.get("items", []):

            video_ids.append(
                item["contentDetails"]["videoId"]
            )

        next_page_token = response.get("nextPageToken")

        if not next_page_token:
            break

    return video_ids


# ==========================================================
# GET VIDEO STATISTICS
# ==========================================================

def get_video_statistics(video_ids):

    video_stats = []

    for i in range(0, len(video_ids), 50):

        batch = video_ids[i:i + 50]

        try:

            request = youtube.videos().list(
                part="snippet,statistics,contentDetails",
                id=",".join(batch)
            )

            response = request.execute()

        except HttpError as e:

            print(e)
            continue

        for video in response.get("items", []):

            snippet = video.get("snippet", {})
            statistics = video.get("statistics", {})
            content = video.get("contentDetails", {})

            video_stats.append({

                "video_id": video.get("id"),

                "channel_id": snippet.get("channelId"),

                "channel_title": snippet.get("channelTitle"),

                "title": snippet.get("title"),

                "published_at": snippet.get("publishedAt"),

                "description": snippet.get("description"),

                "category_id": snippet.get("categoryId"),

                "duration": content.get("duration"),

                "view_count": int(statistics.get("viewCount", 0)),

                "like_count": int(statistics.get("likeCount", 0)),

                "comment_count": int(statistics.get("commentCount", 0)),

                "favorite_count": int(statistics.get("favoriteCount", 0))
            })

    return video_stats


# ==========================================================
# MAIN LOOP
# ==========================================================

all_video_statistics = []

processed_channels = 0

for playlist in playlist_ids:

    if len(all_video_statistics) >= MAX_TOTAL_VIDEOS:
        break

    processed_channels += 1

    print(
        f"\nProcessing Channel {processed_channels}/{len(playlist_ids)}"
    )

    video_ids = get_video_ids(
        playlist,
        max_videos=VIDEOS_PER_CHANNEL
    )

    if not video_ids:
        continue

    stats = get_video_statistics(video_ids)

    remaining = MAX_TOTAL_VIDEOS - len(all_video_statistics)

    all_video_statistics.extend(stats[:remaining])

    print(
        f"Videos Collected : {len(all_video_statistics)}"
    )

    # Small delay to be polite to the API
    time.sleep(0.1)

print("\nFinished Collecting Video Statistics!")

# ==========================================================
# CREATE DATAFRAME
# ==========================================================

video_df = pd.DataFrame(all_video_statistics)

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

print("\n" + "=" * 60)
print("Video Statistics Saved Successfully!")
print("=" * 60)

print(video_df.head())

print("\nTotal Videos :", len(video_df))