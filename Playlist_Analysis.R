library(spotifyr)
library(tidyverse)
library(httr2)
library(fmsb)

Sys.setenv(SPOTIFY_CLIENT_ID = 'insert client id here')
Sys.setenv(SPOTIFY_CLIENT_SECRET = 'insert client secret here')

client_id <- Sys.getenv("SPOTIFY_CLIENT_ID")
client_secret <- Sys.getenv("SPOTIFY_CLIENT_SECRET")

access_token <- get_spotify_authorization_code(
  client_id = client_id,
  client_secret = client_secret,
  scope = "playlist-read-private playlist-read-collaborative"
)
spotify_access_token <- access_token$credentials$access_token

#Getting radiohead playlist
#you can use whatever playlist you like. just change the playlist id (playlists/PLAYLIST ID/items)
radiohead <- request("https://api.spotify.com/v1/playlists/3p0aQbt8T6zAgKW8qwFM0L/items") |>
  req_method("GET") |>
  req_url_query(
    market = "MY",
    limit = "50",
    offset = "0",
  ) |>
  req_headers(
    Authorization = paste0("Bearer ",spotify_access_token),
  ) |>
  req_perform() |>
  resp_body_json()

radiohead$items[[15]]$item$name

#getting taylor swift playlist

taylor <- request("https://api.spotify.com/v1/playlists/0kpXRRcmYPWQjNyWxPu7Rg/items") |>
  req_method("GET") |>
  req_url_query(
    market = "MY",
    limit = "51",
    offset = "0",
  ) |>
  req_headers(
    Authorization = paste0("Bearer ",spotify_access_token),
  ) |>
  req_perform() |>
  resp_body_json()

taylor$items[[15]]$item$duration_ms
unlist(lapply(taylor$items, FUN = function(x) {x$item$duration_ms}))

#create dataframe for radiohead

radiohead_df <- data.frame(
  song_name = unlist(lapply(radiohead$items, FUN = function(x) {x$item$name})),
  song_id = unlist(lapply(radiohead$items, FUN = function(x) {x$item$id})),
  artist_name = unlist(lapply(radiohead$items, FUN = function(x) {x$item$artist[[1]]$name})),
  track_duration = unlist(lapply(radiohead$items, FUN = function(x) {x$item$duration_ms}))
)

#create dataframe for taylor swift

taylor_df <- data.frame(
  song_name = unlist(lapply(taylor$items, FUN = function(x) {x$item$name})),
  song_id = unlist(lapply(taylor$items, FUN = function(x) {x$item$id})),
  artist_name = unlist(lapply(taylor$items, FUN = function(x) {x$item$artist[[1]]$name})),
  track_duration = unlist(lapply(taylor$items, FUN = function(x) {x$item$duration_ms}))
)
#remove ZAYN
taylor_df <- taylor_df |> filter(artist_name != "ZAYN")

# view dataframe
view(taylor_df)
view(radiohead_df)

#do analysis for radiohead
song_info <- vector(mode = "list", length = 50)
for(i in 1:50){
  analysis <- request("https://spotify-audio-features-track-analysis.p.rapidapi.com/tracks/spotify_audio_features") |>
    req_method("GET") |>
    req_url_query(
      spotify_track_id = radiohead_df$song_id[[i]],
      isrc = "CA5KR1821202",
    ) |>
    req_headers(
      `Content-Type` = "application/json",
      `x-rapidapi-host` = "spotify-audio-features-track-analysis.p.rapidapi.com",
      `x-rapidapi-key` = "f8a1f5d52dmsh21ca7ed14bfc891p1511e1jsna51a2b075855",
    ) |>
    req_perform() |>
    resp_body_json()
  
  song_info[[i]] <- as.data.frame(analysis$audio_features)
  
  Sys.sleep(2)
}

features_rh_df <- bind_rows(song_info) |>
  mutate(across(-c(key, duration), as.numeric)) #To convert all cols except key and duration to numeric

radiohead_df <- bind_cols(radiohead_df, features_rh_df) #bind all cols together

#do analysis for taylor swift
song_info_taylor <- vector(mode = "list", length = 50)
for(i in 1:50){
  taylor_analysis <- request("https://spotify-audio-features-track-analysis.p.rapidapi.com/tracks/spotify_audio_features") |>
    req_method("GET") |>
    req_url_query(
      spotify_track_id = taylor_df$song_id[[i]],
      isrc = "CA5KR1821202",
    ) |>
    req_headers(
      `Content-Type` = "application/json",
      `x-rapidapi-host` = "spotify-audio-features-track-analysis.p.rapidapi.com",
      `x-rapidapi-key` = "f8a1f5d52dmsh21ca7ed14bfc891p1511e1jsna51a2b075855",
    ) |>
    req_perform() |>
    resp_body_json()
  
  song_info_taylor[[i]] <- as.data.frame(taylor_analysis$audio_features)
  
  Sys.sleep(2)
}

features_taylor_df <- bind_rows(song_info_taylor) |>
  mutate(across(-c(key, duration), as.numeric))

taylor_df <- bind_cols(taylor_df, features_taylor_df)


#visualisation and analysis
combined_df <- bind_rows(radiohead_df, taylor_df)

features <- c("danceability", "energy", "valence", "acousticness",
              "speechiness", "instrumentalness", "liveness", "tempo")
##radar chart
# Get means per artist
means_df <- combined_df |>
  group_by(artist_name) |>
  summarise(across(all_of(features), mean, na.rm = TRUE)) |>
  column_to_rownames("artist_name")

# fmsb needs max and min rows on top
radar_df <- rbind(
  max = c(1, 1, 1, 1, 1, 1, 1, 200),  # max values per feature
  min = c(0, 0, 0, 0, 0, 0, 0, 0),
  means_df
)

colors <- c("#E41A1C", "#377EB8")

radarchart(radar_df,
           pcol = colors, pfcol = scales::alpha(colors, 0.3), plwd = 2,
           title = "Audio Profile: Radiohead vs Taylor Swift"
)
legend("topright", legend = rownames(means_df), col = colors, lty = 1, lwd = 2)


##bar chart
combined_df |>
  select(artist_name, all_of(features)) |>
  pivot_longer(-artist_name, names_to = "feature", values_to = "value") |>
  group_by(artist_name, feature) |>
  summarise(mean_val = mean(value, na.rm = TRUE)) |>
  ggplot(aes(x = feature, y = mean_val, fill = artist_name)) +
  geom_bar(stat = "identity", position = "dodge", alpha = 0.8) +
  scale_fill_manual(values = c("Radiohead" = "#E41A1C", "Taylor Swift" = "#377EB8")) +
  labs(title = "Mean Audio Features: Radiohead vs Taylor Swift",
       x = NULL, y = "Mean Value", fill = "Artist") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))


##scatter plot
combined_df |>
  ggplot(aes(x = energy, y = valence, color = artist_name)) +
  geom_point(alpha = 0.6, size = 3) +
  geom_smooth(method = "lm", se = TRUE, alpha = 0.2) +
  scale_color_manual(values = c("Radiohead" = "#E41A1C", "Taylor Swift" = "#377EB8")) +
  labs(title = "Mood Map: Energy vs Valence",
       subtitle = "Higher valence = happier, Higher energy = more intense",
       x = "Energy", y = "Valence", color = "Artist") +
  theme_minimal()
