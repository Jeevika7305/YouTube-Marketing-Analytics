import os
import pandas as pd
from dotenv import load_dotenv
from googleapiclient.discovery import build

# --------------------------------------------------
# Load API Key
# --------------------------------------------------

load_dotenv()

API_KEY = os.getenv("YOUTUBE_API_KEY")

# --------------------------------------------------
# Build YouTube Client
# --------------------------------------------------

youtube = build(
    "youtube",
    "v3",
    developerKey=API_KEY
)

# --------------------------------------------------
# Function to Get Channel Statistics
# --------------------------------------------------

def get_channel_statistics(channel_ids):

    request = youtube.channels().list(
        part="snippet,statistics,contentDetails",
        id=",".join(channel_ids)
    )

    response = request.execute()

    channel_data = []

    for item in response["items"]:

        snippet = item.get("snippet", {})
        statistics = item.get("statistics", {})
        content = item.get("contentDetails", {})
        playlists = content.get("relatedPlaylists", {})

        channel = {

            "channel_id": item.get("id"),

            "channel_name": snippet.get("title"),

            "description": snippet.get("description"),

            "country": snippet.get("country"),

            "published_at": snippet.get("publishedAt"),

            "custom_url": snippet.get("customUrl"),

            "subscribers": int(statistics.get("subscriberCount", 0)),

            "total_views": int(statistics.get("viewCount", 0)),

            "total_videos": int(statistics.get("videoCount", 0)),

            "uploads_playlist": playlists.get("uploads")

        }

        channel_data.append(channel)

    return channel_data


# --------------------------------------------------
# Read Search API Dataset
# --------------------------------------------------

df = pd.read_csv("data/youtube_channels.csv")

# Remove duplicate IDs (just to be safe)
channel_ids = df["channel_id"].drop_duplicates().tolist()

print(f"Total Channels Found : {len(channel_ids)}")

# --------------------------------------------------
# Process in Batches of 50
# --------------------------------------------------

all_channel_statistics = []

for i in range(0, len(channel_ids), 50):

    batch = channel_ids[i:i+50]

    print(f"Processing Batch {i//50 + 1}")

    stats = get_channel_statistics(batch)

    all_channel_statistics.extend(stats)

# --------------------------------------------------
# Convert to DataFrame
# --------------------------------------------------

stats_df = pd.DataFrame(all_channel_statistics)

# --------------------------------------------------
# Save CSV
# --------------------------------------------------

stats_df.to_csv("data/channel_statistics.csv", index=False)

print("\n===================================")
print("Channel Statistics Saved Successfully!")
print("===================================")

print(stats_df.head())