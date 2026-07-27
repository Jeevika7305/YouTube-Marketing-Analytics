import os
import pandas as pd
from dotenv import load_dotenv
from googleapiclient.discovery import build

# -----------------------------
# Load API Key
# -----------------------------
load_dotenv()

API_KEY = os.getenv("YOUTUBE_API_KEY")

# -----------------------------
# Build YouTube Client
# -----------------------------
youtube = build(
    "youtube",
    "v3",
    developerKey=API_KEY
)


# ----------------------------------------------------
# Search Channels with Pagination
# ----------------------------------------------------
def search_channels(keyword, total_channels=100):

    channels = []
    page_token = None

    while len(channels) < total_channels:

        # Number of results to request in this API call
        results_needed = min(50, total_channels - len(channels))

        request = youtube.search().list(
            part="snippet",
            q=keyword,
            type="channel",
            maxResults=results_needed,
            pageToken=page_token
        )

        response = request.execute()

        # Extract required information
        for item in response["items"]:

            channel = {
                "search_keyword": keyword,
                "channel_id": item["id"]["channelId"],
                "channel_name": item["snippet"]["title"],
                "description": item["snippet"]["description"],
                "published_at": item["snippet"]["publishedAt"]
            }

            channels.append(channel)

        print(f"{keyword}: Collected {len(channels)} channels")

        # Get next page
        page_token = response.get("nextPageToken")

        # Stop if no more pages exist
        if page_token is None:
            break

    return channels


# ----------------------------------------------------
# Keywords
# ----------------------------------------------------
keywords = [
    "technology",
    "gaming",
    "education",
    "finance",
    "fitness",
    "beauty",
    "travel",
    "food",
    "music",
    "sports"
]


# ----------------------------------------------------
# Collect All Channels
# ----------------------------------------------------
all_channels = []

for keyword in keywords:

    print(f"\nSearching for '{keyword}'...")

    channels = search_channels(
        keyword,
        total_channels=100
    )

    all_channels.extend(channels)


# ----------------------------------------------------
# Convert to DataFrame
# ----------------------------------------------------
df = pd.DataFrame(all_channels)


# ----------------------------------------------------
# Remove Duplicate Channels
# ----------------------------------------------------
df.drop_duplicates(
    subset="channel_id",
    inplace=True
)

df.reset_index(
    drop=True,
    inplace=True
)


# ----------------------------------------------------
# Save Dataset
# ----------------------------------------------------
df.to_csv(
    "youtube_channels.csv",
    index=False
)

print("\n=====================================")
print("Dataset Created Successfully!")
print("=====================================")
print(f"Total Unique Channels: {len(df)}")