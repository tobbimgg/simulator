-- CampaignConfig.lua
-- Chapter progress is persistent and independent of the optional match kill mission.
-- Objectives are cumulative across deployments; no kill quota is required to win a match.
return {
    Chapters = {
        [1] = {
            Name = "Dead City",
            Subtitle = "The First Signal",
            Description = "Secure the outskirts and locate the survivors' emergency radio.",
            RecommendedMap = "City Ruins",
            Kills = 30,
            Waves = 2,
            Reward = 250,
        },
        [2] = {
            Name = "Last Checkpoint",
            Subtitle = "Hold the Line",
            Description = "Push through the military perimeter and restore the checkpoint.",
            RecommendedMap = "Military Base",
            Kills = 55,
            Waves = 3,
            Reward = 400,
        },
        [3] = {
            Name = "Silent Hospital",
            Subtitle = "No One Left Behind",
            Description = "Search the abandoned medical district and secure its supply route.",
            RecommendedMap = "City Ruins",
            Kills = 80,
            Waves = 4,
            Reward = 600,
        },
        [4] = {
            Name = "Final Extraction",
            Subtitle = "Last Flight Out",
            Description = "Clear the extraction perimeter and hold until evacuation is ready.",
            RecommendedMap = "Military Base",
            Kills = 100,
            Waves = 5,
            Reward = 900,
        },
    },
}
