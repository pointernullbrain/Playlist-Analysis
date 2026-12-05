# Playlist Analysis

A comparative R analysis of Spotify playlist tracks from **Radiohead** and **Taylor Swift**. The script retrieves playlist metadata and audio features, then creates a radar chart, grouped bar chart, and energy-versus-valence scatter plot.

## Features

- Authenticates with the Spotify Web API.
- Fetches up to 50 tracks from each playlist.
- Builds tidy data frames containing track metadata and audio features.
- Removes ZAYN's featured tracks from the Taylor Swift playlist data frame.
- Summarizes average audio features by artist.
- Generates visualizations comparing both artists:
  - Radar chart of average audio profiles
  - Bar chart of mean feature values
  - Scatter plot of energy against valence

## Repository files

- `Playlist_Analysis.R` — Spotify authentication, API requests, data preparation, and visualizations.
- `README.md` — Project documentation.

## Requirements

Install R and the following R packages:

```r
install.packages(c("spotifyr", "tidyverse", "httr2", "fmsb"))
```

You will need:

- A Spotify Developer application with a client ID and client secret.
- Access to the RapidAPI endpoint used to retrieve Spotify audio features.

## Spotify setup

1. Create an app in the [Spotify Developer Dashboard](https://developer.spotify.com/dashboard).
2. Add an appropriate redirect URI to your Spotify app.
3. Set your Spotify credentials as environment variables:

```r
Sys.setenv(SPOTIFY_CLIENT_ID = "your_spotify_client_id")
Sys.setenv(SPOTIFY_CLIENT_SECRET = "your_spotify_client_secret")
```

The script requests Spotify authorization for private and collaborative playlists:

```r
scope = "playlist-read-private playlist-read-collaborative"
```

## RapidAPI setup

The script sends track IDs to the Spotify audio-features Track Analysis API hosted on RapidAPI. Add your own RapidAPI key and do not commit it to source control.

A safer pattern is to store the key in an environment variable:

```r
Sys.setenv(RAPIDAPI_KEY = "your_rapidapi_key")
```

Then replace the hard-coded header value in the script with:

```r
`x-rapidapi-key` = Sys.getenv("RAPIDAPI_KEY")
```

## Running the analysis

From R or RStudio:

```r
source("Playlist_Analysis.R")
```

The script authenticates with Spotify, retrieves the two playlists, combines the returned track and feature data, and creates the plots in your R graphics device.

## Customizing the playlists

Change the playlist IDs in these requests:

```r
request("https://api.spotify.com/v1/playlists/PLAYLIST_ID/items")
```

The script currently analyzes:

- Radiohead: `3p0aQbt8T6zAgKW8qwFM0L`
- Taylor Swift: `0kpXRRcmYPWQjNyWxPu7Rg`

You can also adjust the artist/feature labels and display colors in the visualization section.

## Audio feature charts

The radar chart and bar chart compare these features:

- Danceability
- Energy
- Valence
- Acousticness
- Speechiness
- Instrumentalness
- Liveness
- Tempo

The scatter plot visualizes the relationship between energy and valence:

- Higher energy indicates a more intense track.
- Higher valence indicates a happier or more positive track.

## Security note

The current script contains a hard-coded RapidAPI key. Revoke or rotate it, remove it from the source file, and replace it with `Sys.getenv("RAPIDAPI_KEY")` before sharing or publishing the project.

## Limitations

- The loops expect exactly 50 tracks to be returned for both playlists.
- A short delay is included between RapidAPI calls, but API limits or network failures may still interrupt processing.
- The existing code assumes a consistent audio-feature response structure.
- Track availability can vary by market, so `market = "MY"` may affect returned content.
